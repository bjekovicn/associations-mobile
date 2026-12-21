import 'dart:io';

import 'package:associations/app/associations/data/local/models/answered_association_local_model.dart';
import 'package:associations/app/associations/data/local/models/associations_local_model.dart';
import 'package:associations/app/associations/data/local/sources/associations_local_service.dart';
import 'package:associations/app/categories/data/local/models/category_local_model.dart';
import 'package:associations/core/storage/database_version_manager.dart';
import 'package:associations/app/seed/data/local/seed_service.dart';
import 'package:associations/app/settings/data/sources/settings_storage_service.dart';
import 'package:associations/objectbox.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'getUnansweredAssociations excludes previously answered associations',
    (tester) async {
      final harness = await _TestHarness.create(language: 'en');
      addTearDown(harness.dispose);

      await harness.seedService.initializeDatabase();

      final totalCount = harness.store.box<AssociationLocalModel>().count();

      final allBefore = await harness.associationsLocalService
          .getUnansweredAssociations(limit: totalCount);
      expect(allBefore.length, totalCount);

      final first3Ids = allBefore.take(3).map((a) => a.businessId).toList();
      await harness.associationsLocalService.addAnsweredAssociations(first3Ids);

      expect(harness.answeredBox.count(), 3);

      final expectedUnanswered = totalCount - 3;
      final afterAnswering = await harness.associationsLocalService
          .getUnansweredAssociations(limit: expectedUnanswered);

      final returnedIds = afterAnswering.map((a) => a.businessId).toSet();
      for (final answeredId in first3Ids) {
        expect(returnedIds, isNot(contains(answeredId)),
            reason: 'Answered association $answeredId should be excluded');
      }
      expect(afterAnswering.length, expectedUnanswered);
    },
  );

  testWidgets(
    'getUnansweredAssociations recycles oldest answered when all are exhausted',
    (tester) async {
      final harness = await _TestHarness.create(language: 'en');
      addTearDown(harness.dispose);

      await harness.seedService.initializeDatabase();

      final totalCount = harness.store.box<AssociationLocalModel>().count();

      final all = await harness.associationsLocalService
          .getUnansweredAssociations(limit: totalCount);
      expect(all.length, totalCount);
      final allIds = all.map((a) => a.businessId).toList();

      await harness.associationsLocalService.addAnsweredAssociations(allIds);

      expect(harness.answeredBox.count(), totalCount,
          reason: 'All associations should be marked as answered');

      final recycled = await harness.associationsLocalService
          .getUnansweredAssociations(limit: 5);

      expect(recycled, isNotEmpty,
          reason: 'Should recycle oldest answered associations');
      expect(recycled.length, lessThanOrEqualTo(5));

      final recycledIds = recycled.map((a) => a.businessId).toSet();
      expect(recycledIds.every((id) => allIds.contains(id)), isTrue,
          reason: 'Recycled associations must come from the original set');
    },
  );
}

class _TestHarness {
  final Directory tempDir;
  final Store store;
  final SharedPreferences prefs;
  final SettingsStorageService prefsService;
  final DatabaseVersionManager versionManager;
  final SeedService seedService;
  final AssociationsLocalService associationsLocalService;

  _TestHarness._({
    required this.tempDir,
    required this.store,
    required this.prefs,
    required this.prefsService,
    required this.versionManager,
    required this.seedService,
    required this.associationsLocalService,
  });

  static Future<_TestHarness> create({required String language}) async {
    SharedPreferences.setMockInitialValues({
      'language': language,
      'language_manually_selected': true,
    });

    final prefs = await SharedPreferences.getInstance();
    final prefsService = SettingsStorageService(prefs);
    await prefsService.init();

    final tempDir = await Directory.systemTemp.createTemp('associations_gdf_');
    final store = await openStore(
      directory: p.join(tempDir.path, 'objectbox'),
    );
    final versionManager = DatabaseVersionManager(prefs);

    return _TestHarness._(
      tempDir: tempDir,
      store: store,
      prefs: prefs,
      prefsService: prefsService,
      versionManager: versionManager,
      seedService: SeedService(store, versionManager, prefsService),
      associationsLocalService: AssociationsLocalService(store, prefsService),
    );
  }

  Box<CategoryLocalModel> get categoryBox => store.box<CategoryLocalModel>();

  Box<AnsweredAssociationLocalModel> get answeredBox =>
      store.box<AnsweredAssociationLocalModel>();

  Future<void> dispose() async {
    store.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  }
}
