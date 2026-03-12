import 'dart:convert';
import 'dart:developer';
import 'dart:isolate';
import 'package:associations/core/gen/assets.gen.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';

import '/app/associations/data/local/models/associations_local_model.dart';
import '/app/associations/data/local/models/answered_association_local_model.dart';
import '/app/categories/data/local/models/category_local_model.dart';
import '/core/storage/answered_progress_migration.dart';
import '/core/storage/database_version_manager.dart';
import '/core/storage/shared_preferences_module.dart';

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

/// Callback for [Store.runInTransactionAsync]: clears all boxes.
void _resetDatabaseTx(Store store, int _) {
  store.box<CategoryLocalModel>().removeAll();
  store.box<AssociationLocalModel>().removeAll();
  store.box<AnsweredAssociationLocalModel>().removeAll();
}

@lazySingleton
class SeedService {
  final Store _store;
  final Box<AnsweredAssociationLocalModel> _answeredBox;
  final DatabaseVersionManager _versionManager;
  final SharedPreferencesService _prefsService;

  SeedService(
    Store store,
    this._versionManager,
    this._prefsService,
  )   : _store = store,
        _answeredBox = store.box<AnsweredAssociationLocalModel>();

  Future<void> initializeDatabase() async {
    log('[DB INIT] Starting database initialization');

    try {
      final isSeeded = _versionManager.isDatabaseSeeded();
      if (isSeeded) {
        await _migrateLegacyProgressIfNeeded();
      }

      final needsUpdate = _versionManager.needsDataUpdate();
      final currentVersion = _versionManager.getCurrentVersion();
      final currentLanguage = _prefsService.language;
      final needsLanguageReseed = _versionManager.needsLanguageReseed(
        currentLanguage,
      );

      log('[DB INIT] Seeded: $isSeeded, Version: $currentVersion, '
          'Needs update: $needsUpdate, Needs language reseed: $needsLanguageReseed');

      if (!isSeeded) {
        await _performInitialSeed();
      } else if (needsLanguageReseed) {
        await reseedForLanguageChange();
      } else if (needsUpdate) {
        await _performDataUpdate(currentVersion);
      } else {
        log('[DB INIT] Database is up to date');
      }

      log('[DB INIT] Initialization completed');
    } catch (e) {
      log('[DB INIT ERROR] $e');
      rethrow;
    }
  }

  Future<void> _performInitialSeed() async {
    log('[INITIAL SEED] Starting first-time seed');

    final seedData = await _loadSeedData();

    await _store.runInTransactionAsync(
      TxMode.write,
      _replaceSeedDataTx,
      seedData,
    );

    await _versionManager.markDatabaseSeeded();
    await _versionManager.setCurrentVersion(
      DatabaseVersionManager.CURRENT_DATA_VERSION,
    );
    await _versionManager.setSeededLanguage(_prefsService.language);

    log('[INITIAL SEED] Completed');
  }

  Future<void> _performDataUpdate(int fromVersion) async {
    log(
      '[DATA UPDATE] Updating from v$fromVersion to '
      'v${DatabaseVersionManager.CURRENT_DATA_VERSION}',
    );
    final seedData = await _loadSeedData();

    await _store.runInTransactionAsync(
      TxMode.write,
      _replaceAndPruneTx,
      _ReplaceAndPruneParams(
        categories: seedData.categories,
        associations: seedData.associations,
        language: _prefsService.language,
        validAssociationIds:
            seedData.associations.map((a) => a.businessId).toSet(),
      ),
    );

    await _versionManager.setCurrentVersion(
      DatabaseVersionManager.CURRENT_DATA_VERSION,
    );
    await _versionManager.setSeededLanguage(_prefsService.language);

    log('[DATA UPDATE] Update completed successfully');
  }

  Future<_SeedData> _loadSeedData([String? languageOverride]) async {
    log('[SEED] Loading JSON');

    final language = languageOverride ?? _prefsService.language;
    final jsonPath = _getJsonPathForLanguage(language);

    log('[SEED] Using language: $language, path: $jsonPath');

    final jsonString = await rootBundle.loadString(jsonPath);
    return Isolate.run(() => _parseSeedJson(jsonString));
  }

  String _getJsonPathForLanguage(String language) {
    switch (language) {
      case 'de':
        return Assets.data.associationsSeedDe;
      case 'en':
        return Assets.data.associationsSeedEn;
      case 'es':
        return Assets.data.associationsSeedEs;
      case 'fr':
        return Assets.data.associationsSeedFr;
      case 'it':
        return Assets.data.associationsSeedIt;
      case 'no':
        return Assets.data.associationsSeedNo;
      case 'sr':
        return Assets.data.associationsSeedSr;
      default:
        return Assets.data.associationsSeedEn;
    }
  }

  Future<void> reseedForLanguageChange({String? language}) async {
    final nextLanguage = language ?? _prefsService.language;
    log('[LANGUAGE CHANGE] Reseeding database for language: $nextLanguage');

    final seedData = await _loadSeedData(nextLanguage);

    await _store.runInTransactionAsync(
      TxMode.write,
      _replaceAndPruneTx,
      _ReplaceAndPruneParams(
        categories: seedData.categories,
        associations: seedData.associations,
        language: nextLanguage,
        validAssociationIds:
            seedData.associations.map((a) => a.businessId).toSet(),
      ),
    );

    if (_prefsService.language != nextLanguage) {
      await _prefsService.setLanguage(nextLanguage);
    }

    await _versionManager.setSeededLanguage(nextLanguage);
    await _versionManager.setCurrentVersion(
      DatabaseVersionManager.CURRENT_DATA_VERSION,
    );
    await _versionManager.markDatabaseSeeded();

    log('[LANGUAGE CHANGE] Reseed completed');
  }

  Future<void> resetDatabase() async {
    log('[RESET] Resetting database');
    await _store.runInTransactionAsync(TxMode.write, _resetDatabaseTx, 0);
    await _versionManager.resetAllFlags();
    log('[RESET] Complete');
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
