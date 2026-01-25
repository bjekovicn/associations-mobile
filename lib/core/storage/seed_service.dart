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
    log('[DATA UPDATE] Updating from version $fromVersion');

    final answeredAssociations = _answeredBox.getAll();
    log('[DATA UPDATE] Preserving ${answeredAssociations.length} answered associations');

    _categoryBox.removeAll();
    _associationBox.removeAll();

    await _loadAndSeedData();

    _answeredBox.putMany(answeredAssociations);
    log('[DATA UPDATE] Restored ${_answeredBox.count()} answered associations');

    await _versionManager.setCurrentVersion(
      DatabaseVersionManager.CURRENT_DATA_VERSION,
    );

    log('[DATA UPDATE] Completed');
  }

  Future<void> _loadAndSeedData() async {
    log('[SEED] Loading JSON data');

    final jsonString = await rootBundle.loadString(
      'assets/data/associations_seed.json',
    );
    final Map<String, dynamic> data = json.decode(jsonString);

    final categoriesList = data['categories'] as List;
    log('[SEED] Loading ${categoriesList.length} categories');

    final categories = categoriesList.map((cat) {
      return CategoryLocalModel(
        id: cat['id'],
        name: cat['name'],
        photo: cat['photo'],
      );
    }).toList();

    _categoryBox.putMany(categories);
    log('[SEED] Categories loaded: ${_categoryBox.count()}');

    final associationsList = data['associations'] as List;
    log('[SEED] Loading ${associationsList.length} associations');

    final categoryMap = <int, String>{};
    for (var cat in categories) {
      categoryMap[cat.id] = cat.name;
    }

    final associations = associationsList.map((assoc) {
      final categoryId = assoc['categoryId'] as int;
      final categoryName = categoryMap[categoryId] ?? 'Unknown';

      return AssociationLocalModel(
        id: assoc['id'],
        name: assoc['name'],
        description: assoc['description'],
        categoryId: categoryId,
        categoryName: categoryName,
      );
    }).toList();

    _associationBox.putMany(associations);
    log('[SEED] Associations loaded: ${_associationBox.count()}');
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
