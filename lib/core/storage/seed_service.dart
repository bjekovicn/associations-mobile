import 'dart:convert';
import 'dart:developer';
import 'package:associations/core/gen/assets.gen.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';

import '/app/associations/data/local/models/associations_local_model.dart';
import '/app/associations/data/local/models/answered_association_local_model.dart';
import '/app/categories/data/local/models/category_local_model.dart';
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
      final needsUpdate = _versionManager.needsDataUpdate();
      final currentVersion = _versionManager.getCurrentVersion();
      final currentLanguage = _prefsService.language;
      final needsLanguageReseed = _versionManager.needsLanguageReseed(currentLanguage);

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

    _replaceSeedData(seedData, clearAnswered: false);

    await _versionManager.markDatabaseSeeded();
    await _versionManager.setCurrentVersion(
      DatabaseVersionManager.CURRENT_DATA_VERSION,
    );
    await _versionManager.setSeededLanguage(_prefsService.language);

    log('[INITIAL SEED] Completed');
  }

  Future<void> _performDataUpdate(int fromVersion) async {
    log('[DATA UPDATE] Updating from v$fromVersion to v${DatabaseVersionManager.CURRENT_DATA_VERSION}');
    final answeredMap = {
      for (final a in _answeredBox.getAll()) a.associationBusinessId: a,
    };
    final seedData = await _loadSeedData();

    log('[DATA UPDATE] Preserving ${answeredMap.length} answered associations');

    _store.runInTransaction(TxMode.write, () {
      _categoryBox.removeAll();
      _associationBox.removeAll();
      _answeredBox.removeAll();

      _upsertSeedData(seedData);

      final associationsByBusinessId = {
        for (final a in _associationBox.getAll()) a.businessId: a,
      };

      final restoredAnswered = <AnsweredAssociationLocalModel>[];

      for (final entry in answeredMap.entries) {
        final businessId = entry.key;
        final old = entry.value;

        if (associationsByBusinessId.containsKey(businessId)) {
          restoredAnswered.add(
            AnsweredAssociationLocalModel(
              associationBusinessId: businessId,
              answeredAt: old.answeredAt,
            ),
          );
        } else {
          log('[DATA UPDATE] Association with business ID $businessId no longer exists');
        }
      }

      _answeredBox.putMany(restoredAnswered);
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

    // Language seed files do not share stable business IDs, so replace
    // the localized content completely to avoid stale or duplicate rows.
    _replaceSeedData(seedData, clearAnswered: true);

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

  void _replaceSeedData(_SeedData seedData, {required bool clearAnswered}) {
    _store.runInTransaction(TxMode.write, () {
      _categoryBox.removeAll();
      _associationBox.removeAll();

      if (clearAnswered) {
        _answeredBox.removeAll();
      }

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
