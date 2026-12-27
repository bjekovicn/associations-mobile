import 'dart:convert';
import 'dart:developer';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';

import '/app/associations/data/answered_progress_migration.dart';
import '/app/associations/data/services/local/database_version_local_service.dart';
import '/app/associations/data/models/answered_association_local_model.dart';
import '/app/associations/data/models/association_local_model.dart';
import '/app/associations/data/models/category_local_model.dart';
import '/app/associations/domain/repositories/seed_repository.dart';
import '/core/config/supported_languages.dart';

/// Callback for [Store.runInTransactionAsync]: replaces all seed data.
void _replaceSeedDataTx(Store store, _SeedData seedData) {
  store.box<CategoryLocalModel>().removeAll();
  store.box<AssociationLocalModel>().removeAll();
  store.box<CategoryLocalModel>().putMany(seedData.categories);
  store.box<AssociationLocalModel>().putMany(seedData.associations);
}

/// Callback for [Store.runInTransactionAsync]: replaces seed data and prunes
/// stale answered progress entries for the given language.
void _replaceAndPruneTx(Store store, _ReplaceAndPruneParams params) {
  store.box<CategoryLocalModel>().removeAll();
  store.box<AssociationLocalModel>().removeAll();
  store.box<CategoryLocalModel>().putMany(params.categories);
  store.box<AssociationLocalModel>().putMany(params.associations);

  final answeredBox = store.box<AnsweredAssociationLocalModel>();
  final existingAnswered = answeredBox.getAll();
  final keptAnswered = AnsweredProgressMigration.pruneForLanguage(
    existingAnswered,
    language: params.language,
    validAssociationIds: params.validAssociationIds,
  );

  if (existingAnswered.length != keptAnswered.length) {
    answeredBox.removeAll();
    answeredBox.putMany(keptAnswered);
    log('[SEED] Pruned ${existingAnswered.length - keptAnswered.length} '
        'stale answered associations for language ${params.language}');
  }
}

/// Callback for [Store.runInTransactionAsync]: writes migrated progress.
void _migrateLegacyProgressTx(
  Store store,
  List<AnsweredAssociationLocalModel> migratedItems,
) {
  final answeredBox = store.box<AnsweredAssociationLocalModel>();
  answeredBox.removeAll();
  answeredBox.putMany(migratedItems);
}

@LazySingleton(as: SeedRepository)
class SeedRepositoryImpl implements SeedRepository {
  final Store _store;
  final Box<AnsweredAssociationLocalModel> _answeredBox;
  final DatabaseVersionLocalService _versionManager;

  SeedRepositoryImpl(
    Store store,
    this._versionManager,
  )  : _store = store,
        _answeredBox = store.box<AnsweredAssociationLocalModel>();

  @override
  Future<void> initialize({required String language}) async {
    log('[DB INIT] Starting database initialization');

    try {
      final isSeeded = _versionManager.isDatabaseSeeded();
      if (isSeeded) {
        await _migrateLegacyProgressIfNeeded();
      }

      final needsUpdate = _versionManager.needsDataUpdate();
      final currentVersion = _versionManager.getCurrentVersion();
      final needsLanguageReseed = _versionManager.needsLanguageReseed(
        language,
      );

      log('[DB INIT] Seeded: $isSeeded, Version: $currentVersion, '
          'Needs update: $needsUpdate, Needs language reseed: $needsLanguageReseed');

      if (!isSeeded) {
        await _performInitialSeed(language);
      } else if (needsLanguageReseed) {
        await replaceData(language: language);
        await markSeeded(language: language);
      } else if (needsUpdate) {
        await _performDataUpdate(currentVersion, language);
      } else {
        log('[DB INIT] Database is up to date');
      }

      log('[DB INIT] Initialization completed');
    } catch (e) {
      log('[DB INIT ERROR] $e');
      rethrow;
    }
  }

  Future<void> _performInitialSeed(String language) async {
    log('[INITIAL SEED] Starting first-time seed');

    final seedData = await _loadSeedData(language);

    await _store.runInTransactionAsync(
      TxMode.write,
      _replaceSeedDataTx,
      seedData,
    );

    await _versionManager.markDatabaseSeeded();
    await _versionManager.setCurrentVersion(
      DatabaseVersionLocalService.CURRENT_DATA_VERSION,
    );
    await _versionManager.setSeededLanguage(language);

    log('[INITIAL SEED] Completed');
  }

  Future<void> _performDataUpdate(int fromVersion, String language) async {
    log(
      '[DATA UPDATE] Updating from v$fromVersion to '
      'v${DatabaseVersionLocalService.CURRENT_DATA_VERSION}',
    );
    final seedData = await _loadSeedData(language);

    await _store.runInTransactionAsync(
      TxMode.write,
      _replaceAndPruneTx,
      _ReplaceAndPruneParams(
        categories: seedData.categories,
        associations: seedData.associations,
        language: language,
        validAssociationIds:
            seedData.associations.map((a) => a.businessId).toSet(),
      ),
    );

    await _versionManager.setCurrentVersion(
      DatabaseVersionLocalService.CURRENT_DATA_VERSION,
    );
    await _versionManager.setSeededLanguage(language);

    log('[DATA UPDATE] Update completed successfully');
  }

  Future<_SeedData> _loadSeedData(String language) async {
    log('[SEED] Loading JSON');

    final jsonPath = _getJsonPathForLanguage(language);

    log('[SEED] Using language: $language, path: $jsonPath');

    final jsonString = await rootBundle.loadString(jsonPath);
    return Isolate.run(() => _parseSeedJson(jsonString));
  }

  String _getJsonPathForLanguage(String language) {
    final lang = SupportedLanguage.fromCode(language) ?? SupportedLanguage.fallback;
    return lang.seedAssetPath;
  }

  @override
  Future<void> replaceData({required String language}) async {
    log('[LANGUAGE CHANGE] Reseeding database for language: $language');

    final seedData = await _loadSeedData(language);

    await _store.runInTransactionAsync(
      TxMode.write,
      _replaceAndPruneTx,
      _ReplaceAndPruneParams(
        categories: seedData.categories,
        associations: seedData.associations,
        language: language,
        validAssociationIds:
            seedData.associations.map((a) => a.businessId).toSet(),
      ),
    );
  }

  @override
  Future<void> markSeeded({required String language}) async {
    await _versionManager.setSeededLanguage(language);
    await _versionManager.setCurrentVersion(
      DatabaseVersionLocalService.CURRENT_DATA_VERSION,
    );
    await _versionManager.markDatabaseSeeded();

    log('[LANGUAGE CHANGE] Reseed completed');
  }

  Future<void> _migrateLegacyProgressIfNeeded() async {
    final seededLanguage =
        _versionManager.getSeededLanguage() ?? _inferLegacySeededLanguage();
    final existingAnswered = await _answeredBox.getAllAsync();
    final existingProgressKeys =
        existingAnswered.map((item) => item.progressKey).toSet();
    final didMigrate =
        existingAnswered.any((item) => item.languageCode.isEmpty) ||
        existingProgressKeys.length != existingAnswered.length;

    if (didMigrate) {
      final migratedAnswered = AnsweredProgressMigration.backfillLanguage(
        existingAnswered,
        seededLanguage,
      );
      await _store.runInTransactionAsync(
        TxMode.write,
        _migrateLegacyProgressTx,
        migratedAnswered,
      );
    }

    if (_versionManager.getSeededLanguage() == null) {
      await _versionManager.setSeededLanguage(seededLanguage);
    }
  }

  String _inferLegacySeededLanguage() {
    return 'sr';
  }
}

_SeedData _parseSeedJson(String jsonString) {
  final data = json.decode(jsonString);
  return _SeedData(
    categories: (data['categories'] as List<dynamic>)
        .map(
          (cat) => CategoryLocalModel(
            businessId: cat['id'] as int,
            name: cat['name'] as String,
            photo: cat['photo'] as String?,
            needsUnlock: cat['needsUnlock'] as bool? ?? false,
          ),
        )
        .toList(),
    associations: (data['associations'] as List<dynamic>)
        .map(
          (assoc) => AssociationLocalModel(
            businessId: assoc['id'] as int,
            name: assoc['name'] as String,
            description: assoc['description'] as String?,
            categoryId: assoc['categoryId'] as int,
          ),
        )
        .toList(),
  );
}

class _SeedData {
  final List<CategoryLocalModel> categories;
  final List<AssociationLocalModel> associations;

  const _SeedData({
    required this.categories,
    required this.associations,
  });
}

class _ReplaceAndPruneParams {
  final List<CategoryLocalModel> categories;
  final List<AssociationLocalModel> associations;
  final String language;
  final Set<int> validAssociationIds;

  const _ReplaceAndPruneParams({
    required this.categories,
    required this.associations,
    required this.language,
    required this.validAssociationIds,
  });
}
