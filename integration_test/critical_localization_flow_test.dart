import 'dart:convert';
import 'dart:io';

import 'package:associations/app/associations/data/local/mappers/associations_local_mapper.dart';
import 'package:associations/app/associations/data/local/models/answered_association_local_model.dart';
import 'package:associations/app/associations/data/local/models/associations_local_model.dart';
import 'package:associations/app/associations/data/local/sources/associations_local_service.dart';
import 'package:associations/app/categories/data/local/models/category_local_model.dart';
import 'package:associations/core/storage/database_version_manager.dart';
import 'package:associations/core/storage/seed_service.dart';
import 'package:associations/core/storage/shared_preferences_module.dart';
import 'package:associations/objectbox.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('initial seed loads English data from JSON into ObjectBox', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);
    final expected = await _SeedFixture.load('en');

    await harness.seedService.initializeDatabase();

    expect(harness.categoryBox.count(), expected.categories.length);
    expect(harness.associationBox.count(), expected.associations.length);
    expect(harness.categoryName(1), expected.categoryName(1));
    expect(harness.associationName(1), expected.associationName(1));
    expect(harness.versionManager.isDatabaseSeeded(), isTrue);
    expect(
      harness.versionManager.getCurrentVersion(),
      DatabaseVersionManager.CURRENT_DATA_VERSION,
    );
    expect(harness.versionManager.getSeededLanguage(), 'en');
  });

  testWidgets('initializeDatabase auto-reseeds when stored language changes', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.seedService.initializeDatabase();
    await harness.prefsService.setLanguage('de');
    await harness.seedService.initializeDatabase();

    expect(harness.versionManager.getSeededLanguage(), 'de');
    expect(harness.categoryName(1), 'Geschichte');
    expect(harness.associationName(1), 'Zweiter Weltkrieg');
  });

  testWidgets('initializeDatabase does not reseed again when language and version are unchanged', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.seedService.initializeDatabase();
    await harness.associationsLocalService.addAnsweredAssociations([1, 2]);
    final categoryCountBefore = harness.categoryBox.count();
    final associationCountBefore = harness.associationBox.count();
    final categoryNameBefore = harness.categoryName(1);
    final associationNameBefore = harness.associationName(1);

    await harness.seedService.initializeDatabase();

    expect(harness.categoryBox.count(), categoryCountBefore);
    expect(harness.associationBox.count(), associationCountBefore);
    expect(harness.categoryName(1), categoryNameBefore);
    expect(harness.associationName(1), associationNameBefore);
    expect(harness.progressKeys(), unorderedEquals(['en:1', 'en:2']));
  });

  testWidgets('Spanish seed keeps English category coverage and section counts', (
    tester,
  ) async {
    final english = await _SeedFixture.load('en');
    final spanish = await _SeedFixture.load('es');
    final spanishCounts = <int, int>{};

    for (final association in spanish.associations) {
      final categoryId = association['categoryId'] as int;
      spanishCounts[categoryId] = (spanishCounts[categoryId] ?? 0) + 1;
    }

    expect(spanish.categories.length, english.categories.length);
    expect(
      spanish.categories.map((category) => category['id']).toList(),
      english.categories.map((category) => category['id']).toList(),
    );
    expect(
      spanish.categories.map((category) => category['photo']).toList(),
      english.categories.map((category) => category['photo']).toList(),
    );
    expect(spanish.associations.length, 1900);
    expect(spanishCounts[1], 100);
    expect(spanishCounts[2], 100);
    expect(spanishCounts[3], 100);
    expect(spanishCounts[4], 100);
    expect(spanishCounts[5], 100);
    expect(spanishCounts[6], 100);
    expect(spanishCounts[7], 100);
    expect(spanishCounts[8], 100);
    expect(spanishCounts[9], 100);
    expect(spanishCounts[10], 100);
    expect(spanishCounts[11], 100);
    expect(spanishCounts[12], 100);
    expect(spanishCounts[13], 100);
    expect(spanishCounts[14], 100);
    expect(spanishCounts[15], 100);
    expect(spanishCounts[16], 100);
    expect(spanishCounts[17], 100);
    expect(spanishCounts[18], 100);
    expect(spanishCounts[19], 100);
    expect(
      spanish.associations.map((association) => association['name']).toSet().length,
      spanish.associations.length,
    );
  });

  testWidgets('Norwegian seed loads categories correctly', (
    tester,
  ) async {
    final norwegian = await _SeedFixture.load('no');

    expect(norwegian.categories.length, 19);
    expect(norwegian.categoryName(1), 'Historie');
    expect(norwegian.categoryName(2), 'Gjenstander');
    expect(norwegian.associations.length, 2850);
  });

  testWidgets('game-facing categories and associations stay in the same language', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.seedService.initializeDatabase();
    final catMap = harness.categoryMap;
    expect(harness.associationByBusinessId(1).toEntity(catMap).name, 'World War II');
    expect(harness.associationByBusinessId(1).toEntity(catMap).category.name, 'History');

    await harness.seedService.reseedForLanguageChange(language: 'de');

    final gameCandidates = await harness.associationsLocalService
        .getUnansweredAssociations(limit: 10, categoryIds: const [1]);
    final catMapDe = harness.categoryMap;
    final mappedNames = gameCandidates
        .map((association) => association.toEntity(catMapDe).category.name)
        .toSet();

    expect(mappedNames, {'Geschichte'});
    expect(harness.associationByBusinessId(1).toEntity(catMapDe).name, 'Zweiter Weltkrieg');
    expect(
      harness.associationByBusinessId(1).toEntity(catMapDe).category.name,
      'Geschichte',
    );
  });

  testWidgets('language switches keep answered history isolated per language', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.seedService.initializeDatabase();
    await harness.associationsLocalService.addAnsweredAssociations([1, 2]);

    await harness.seedService.reseedForLanguageChange(language: 'de');
    await harness.associationsLocalService.addAnsweredAssociations([1]);

    expect(harness.progressKeys(), unorderedEquals(['en:1', 'en:2', 'de:1']));

    await harness.seedService.reseedForLanguageChange(language: 'en');
    expect(harness.progressKeys(), unorderedEquals(['en:1', 'en:2', 'de:1']));

    await harness.seedService.reseedForLanguageChange(language: 'de');
    expect(harness.progressKeys(), unorderedEquals(['en:1', 'en:2', 'de:1']));
  });

  testWidgets('language reseed prunes stale answered IDs only for the active language', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.seedService.initializeDatabase();
    harness.answeredBox.putMany([
      AnsweredAssociationLocalModel(
        associationBusinessId: 999999,
        languageCode: 'en',
      ),
      AnsweredAssociationLocalModel(
        associationBusinessId: 999999,
        languageCode: 'de',
      ),
      AnsweredAssociationLocalModel(
        associationBusinessId: 999999,
        languageCode: 'sr',
      ),
    ]);

    await harness.seedService.reseedForLanguageChange(language: 'en');

    expect(harness.progressKeys(), isNot(contains('en:999999')));
    expect(harness.progressKeys(), contains('de:999999'));
    expect(harness.progressKeys(), contains('sr:999999'));
  });

  testWidgets('legacy answered history gets migrated into a language namespace', (
    tester,
  ) async {
    final harness = await _TestHarness.create(
      language: 'sr',
      initialPrefs: {
        'database_seeded': true,
        'data_version': DatabaseVersionManager.CURRENT_DATA_VERSION,
      },
    );
    addTearDown(harness.dispose);

    harness.answeredBox.putMany([
      AnsweredAssociationLocalModel(
        associationBusinessId: 2000,
        languageCode: '',
      ),
      AnsweredAssociationLocalModel(
        associationBusinessId: 2000,
        languageCode: 'sr',
      ),
    ]);

    await harness.seedService.initializeDatabase();

    expect(harness.progressKeys(), ['sr:2000']);
    expect(harness.versionManager.getSeededLanguage(), 'sr');
  });
}

class _TestHarness {
  final Directory tempDir;
  final Store store;
  final SharedPreferences prefs;
  final SharedPreferencesService prefsService;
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

  static Future<_TestHarness> create({
    required String language,
    Map<String, Object>? initialPrefs,
  }) async {
    SharedPreferences.setMockInitialValues({
      'language': language,
      'language_manually_selected': true,
      ...?initialPrefs,
    });

    final prefs = await SharedPreferences.getInstance();
    final prefsService = SharedPreferencesService(prefs);
    await prefsService.init();

    final tempDir = await Directory.systemTemp.createTemp('associations_it_');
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

  Box<AssociationLocalModel> get associationBox =>
      store.box<AssociationLocalModel>();

  Map<int, CategoryLocalModel> get categoryMap => {
        for (final c in categoryBox.getAll()) c.businessId: c,
      };

  Box<AnsweredAssociationLocalModel> get answeredBox =>
      store.box<AnsweredAssociationLocalModel>();

  String categoryName(int businessId) {
    return categoryBox
        .getAll()
        .firstWhere((category) => category.businessId == businessId)
        .name;
  }

  String associationName(int businessId) {
    return associationBox
        .getAll()
        .firstWhere((association) => association.businessId == businessId)
        .name;
  }

  AssociationLocalModel associationByBusinessId(int businessId) {
    return associationBox
        .getAll()
        .firstWhere((association) => association.businessId == businessId);
  }

  List<String> progressKeys() {
    final keys = answeredBox.getAll().map((item) => item.progressKey).toList();
    keys.sort();
    return keys;
  }

  Future<void> dispose() async {
    store.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  }
}

class _SeedFixture {
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> associations;

  const _SeedFixture({
    required this.categories,
    required this.associations,
  });

  static Future<_SeedFixture> load(String language) async {
    final jsonString = await rootBundle.loadString(
      'assets/data/associations_seed_$language.json',
    );
    final data = json.decode(jsonString) as Map<String, dynamic>;

    return _SeedFixture(
      categories: (data['categories'] as List<dynamic>)
          .cast<Map<String, dynamic>>(),
      associations: (data['associations'] as List<dynamic>)
          .cast<Map<String, dynamic>>(),
    );
  }

  String categoryName(int businessId) {
    return categories
        .firstWhere((category) => category['id'] == businessId)['name']
        as String;
  }

  String associationName(int businessId) {
    return associations
        .firstWhere((association) => association['id'] == businessId)['name']
        as String;
  }
}
