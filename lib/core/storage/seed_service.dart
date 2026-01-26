import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';

import '/app/associations/data/local/models/associations_local_model.dart';
import '/app/associations/data/local/models/answered_association_local_model.dart';
import '/app/categories/data/local/models/category_local_model.dart';
import '/core/storage/database_version_manager.dart';

@lazySingleton
class SeedService {
  final Box<CategoryLocalModel> _categoryBox;
  final Box<AssociationLocalModel> _associationBox;
  final Box<AnsweredAssociationLocalModel> _answeredBox;
  final DatabaseVersionManager _versionManager;

  SeedService(
    Store store,
    this._versionManager,
  )   : _categoryBox = store.box<CategoryLocalModel>(),
        _associationBox = store.box<AssociationLocalModel>(),
        _answeredBox = store.box<AnsweredAssociationLocalModel>();

  Future<void> initializeDatabase() async {
    log('[DB INIT] Starting database initialization');

    try {
      final isSeeded = _versionManager.isDatabaseSeeded();
      final needsUpdate = _versionManager.needsDataUpdate();
      final currentVersion = _versionManager.getCurrentVersion();

      log('[DB INIT] Seeded: $isSeeded, Version: $currentVersion, Needs update: $needsUpdate');

      if (!isSeeded) {
        await _performInitialSeed();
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

    _categoryBox.removeAll();
    _associationBox.removeAll();

    await _loadAndSeedData();

    await _versionManager.markDatabaseSeeded();
    await _versionManager.setCurrentVersion(
      DatabaseVersionManager.CURRENT_DATA_VERSION,
    );

    log('[INITIAL SEED] Completed');
  }

  Future<void> _performDataUpdate(int fromVersion) async {
    log('[DATA UPDATE] Updating from v$fromVersion to v${DatabaseVersionManager.CURRENT_DATA_VERSION}');
    final answeredMap = {
      for (final a in _answeredBox.getAll()) a.associationBusinessId: a,
    };

    log('[DATA UPDATE] Preserving ${answeredMap.length} answered associations');

    _categoryBox.removeAll();
    _associationBox.removeAll();
    _answeredBox.removeAll();

    await _loadAndSeedData();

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

    log('[DATA UPDATE] Update completed successfully');
  }

  Future<void> _loadAndSeedData() async {
    log('[SEED] Loading JSON');

    final jsonString =
        await rootBundle.loadString('assets/data/associations_seed.json');
    final data = json.decode(jsonString);

    // ---------------- CATEGORIES ----------------
    final existingCategories = {
      for (final c in _categoryBox.getAll()) c.businessId: c,
    };

    for (final cat in data['categories']) {
      final model = CategoryLocalModel(
        businessId: cat['id'],
        name: cat['name'],
        photo: cat['photo'],
      );

      final existing = existingCategories[model.businessId];
      if (existing != null) {
        model.objectBoxId = existing.objectBoxId;
      }

      _categoryBox.put(model);
    }

    // ---------------- ASSOCIATIONS ----------------
    final existingAssociations = {
      for (final a in _associationBox.getAll()) a.businessId: a,
    };

    for (final assoc in data['associations']) {
      final model = AssociationLocalModel(
        businessId: assoc['id'],
        name: assoc['name'],
        description: assoc['description'],
        categoryId: assoc['categoryId'],
      );

      final existing = existingAssociations[model.businessId];
      if (existing != null) {
        model.objectBoxId = existing.objectBoxId;
      }

      _associationBox.put(model);
    }

    log('[SEED] Done');
  }

  Future<void> resetDatabase() async {
    log('[RESET] Resetting database');
    _categoryBox.removeAll();
    _associationBox.removeAll();
    _answeredBox.removeAll();
    await _versionManager.resetAllFlags();
    log('[RESET] Complete');
  }
}
