import 'dart:io';

import 'package:associations/app/associations/data/models/answered_association_local_model.dart';
import 'package:associations/app/associations/data/models/association_local_model.dart';
import 'package:associations/app/associations/data/local/sources/associations_storage_service.dart';
import 'package:associations/app/associations/data/models/category_local_model.dart';
import 'package:associations/app/associations/data/local/sources/database_version_storage_service.dart';
import 'package:associations/app/associations/data/local/repositories/seed_repository_impl.dart';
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

      await harness.initializeDatabase();

      final totalCount = harness.store.box<AssociationLocalModel>().count();

      final allBefore = await harness.associationsStorage
          .getUnansweredAssociations(
              language: harness.prefsService.language, limit: totalCount);
      expect(allBefore.length, totalCount);

      final first3Ids = allBefore.take(3).map((a) => a.businessId).toList();
      await harness.associationsStorage.addAnsweredAssociations(
        first3Ids,
        language: harness.prefsService.language,
      );

      expect(harness.answeredBox.count(), 3);

      final expectedUnanswered = totalCount - 3;
      final afterAnswering = await harness.associationsStorage
          .getUnansweredAssociations(
              language: harness.prefsService.language,
              limit: expectedUnanswered);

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

      await harness.initializeDatabase();

      final totalCount = harness.store.box<AssociationLocalModel>().count();

      final all = await harness.associationsStorage.getUnansweredAssociations(
          language: harness.prefsService.language, limit: totalCount);
      expect(all.length, totalCount);
      final allIds = all.map((a) => a.businessId).toList();

      await harness.associationsStorage.addAnsweredAssociations(
        allIds,
        language: harness.prefsService.language,
      );

      expect(harness.answeredBox.count(), totalCount,
          reason: 'All associations should be marked as answered');

      final recycled = await harness.associationsStorage
          .getUnansweredAssociations(
              language: harness.prefsService.language, limit: 5);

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
  final DatabaseVersionStorageService versionManager;
  final SeedRepositoryImpl seedRepository;
  final AssociationsStorageService associationsStorage;

  _TestHarness._({
    required this.tempDir,
    required this.store,
    required this.prefs,
    required this.prefsService,
    required this.versionManager,
    required this.seedRepository,
    required this.associationsStorage,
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
    final versionManager = DatabaseVersionStorageService(prefs);

    return _TestHarness._(
      tempDir: tempDir,
      store: store,
      prefs: prefs,
      prefsService: prefsService,
      versionManager: versionManager,
      seedRepository: SeedRepositoryImpl(store, versionManager),
      associationsStorage: AssociationsStorageService(store),
    );
  }

  /// What the app does at every start.
  Future<void> initializeDatabase() =>
      seedRepository.initialize(language: prefsService.language);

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
