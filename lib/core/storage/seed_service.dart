import 'dart:convert';
import 'dart:developer';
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

@lazySingleton
class SeedService {
  final Store _store;
  final Box<CategoryLocalModel> _categoryBox;
  final Box<AssociationLocalModel> _associationBox;
  final Box<AnsweredAssociationLocalModel> _answeredBox;
  final DatabaseVersionManager _versionManager;
  final SharedPreferencesService _prefsService;

  SeedService(
    Store store,
    this._versionManager,
    this._prefsService,
  )   : _store = store,
        _categoryBox = store.box<CategoryLocalModel>(),
        _associationBox = store.box<AssociationLocalModel>(),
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

    _replaceSeedData(seedData);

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

    _store.runInTransaction(TxMode.write, () {
      _categoryBox.removeAll();
      _associationBox.removeAll();

      _upsertSeedData(seedData);
      _pruneAnsweredProgressForLanguage(
        _prefsService.language,
        seedData.associations.map((association) => association.businessId),
      );
    });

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

  void _upsertSeedData(_SeedData seedData) {
    final existingCategories = {
      for (final c in _categoryBox.getAll()) c.businessId: c.objectBoxId,
    };
    final existingAssociations = {
      for (final a in _associationBox.getAll()) a.businessId: a.objectBoxId,
    };

    for (final category in seedData.categories) {
      category.objectBoxId = existingCategories[category.businessId] ?? 0;
    }

    for (final association in seedData.associations) {
      association.objectBoxId =
          existingAssociations[association.businessId] ?? 0;
    }

    _categoryBox.putMany(seedData.categories);
    _associationBox.putMany(seedData.associations);

    log(
      '[SEED] Upserted ${seedData.categories.length} categories and '
      '${seedData.associations.length} associations',
    );
  }

  String _getJsonPathForLanguage(String language) {
    switch (language) {
      case 'de':
        return Assets.data.associationsSeedDe;
      case 'en':
        return Assets.data.associationsSeedEn;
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

    _replaceSeedData(seedData);
    _pruneAnsweredProgressForLanguage(
      nextLanguage,
      seedData.associations.map((association) => association.businessId),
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
    _categoryBox.removeAll();
    _associationBox.removeAll();
    _answeredBox.removeAll();
    await _versionManager.resetAllFlags();
    log('[RESET] Complete');
  }

  Future<void> _migrateLegacyProgressIfNeeded() async {
    final seededLanguage =
        _versionManager.getSeededLanguage() ?? _inferLegacySeededLanguage();
    final existingAnswered = _answeredBox.getAll();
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
      _store.runInTransaction(TxMode.write, () {
        _answeredBox.removeAll();
        _answeredBox.putMany(migratedAnswered);
      });
    }

    if (_versionManager.getSeededLanguage() == null) {
      await _versionManager.setSeededLanguage(seededLanguage);
    }
  }

  String _inferLegacySeededLanguage() {
    return 'sr';
  }

  void _pruneAnsweredProgressForLanguage(
    String language,
    Iterable<int> validAssociationIds,
  ) {
    final existingAnswered = _answeredBox.getAll();
    final keptAnswered = AnsweredProgressMigration.pruneForLanguage(
      existingAnswered,
      language: language,
      validAssociationIds: validAssociationIds.toSet(),
    );
    final removedCount = existingAnswered.length - keptAnswered.length;

    if (removedCount > 0) {
      _store.runInTransaction(TxMode.write, () {
        _answeredBox.removeAll();
        _answeredBox.putMany(keptAnswered);
      });
      log(
        '[SEED] Pruned $removedCount stale answered associations '
        'for language $language',
      );
    }
  }

  void _replaceSeedData(_SeedData seedData) {
    _store.runInTransaction(TxMode.write, () {
      _categoryBox.removeAll();
      _associationBox.removeAll();

      _categoryBox.putMany(seedData.categories);
      _associationBox.putMany(seedData.associations);
    });

    log(
      '[SEED] Replaced data with ${seedData.categories.length} categories and '
      '${seedData.associations.length} associations',
    );
  }
}

class _SeedData {
  final List<CategoryLocalModel> categories;
  final List<AssociationLocalModel> associations;

  const _SeedData({
    required this.categories,
    required this.associations,
  });
}
