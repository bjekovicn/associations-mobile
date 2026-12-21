import 'dart:convert';
import 'dart:io';

import 'package:associations/app/associations/data/local/repositories/seed_repository_impl.dart';
import 'package:associations/app/associations/data/local/sources/associations_storage_service.dart';
import 'package:associations/app/associations/data/local/sources/database_version_storage_service.dart';
import 'package:associations/app/associations/data/mappers/association_local_mapper.dart';
import 'package:associations/app/associations/data/models/answered_association_local_model.dart';
import 'package:associations/app/associations/data/models/association_local_model.dart';
import 'package:associations/app/associations/data/models/category_local_model.dart';
import 'package:associations/app/settings/data/sources/settings_storage_service.dart';
import 'package:associations/core/config/supported_languages.dart';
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

    await harness.initializeDatabase();

    expect(harness.categoryBox.count(), expected.categories.length);
    expect(harness.associationBox.count(), expected.associations.length);
    expect(harness.categoryName(1), expected.categoryName(1));
    expect(harness.associationName(1), expected.associationName(1));
    expect(harness.versionManager.isDatabaseSeeded(), isTrue);
    expect(
      harness.versionManager.getCurrentVersion(),
      DatabaseVersionStorageService.CURRENT_DATA_VERSION,
    );
    expect(harness.versionManager.getSeededLanguage(), 'en');
  });

  testWidgets('initializeDatabase auto-reseeds when stored language changes', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.initializeDatabase();
    await harness.prefsService.setLanguage('de');
    await harness.initializeDatabase();

    expect(harness.versionManager.getSeededLanguage(), 'de');
    expect(harness.categoryName(1), 'Geschichte');
    expect(harness.associationName(1), 'Zweiter Weltkrieg');
  });

  testWidgets('initializeDatabase does not reseed again when language and version are unchanged', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.initializeDatabase();
    await harness.associationsStorage.addAnsweredAssociations(
      [1, 2],
      language: harness.prefsService.language,
    );
    final categoryCountBefore = harness.categoryBox.count();
    final associationCountBefore = harness.associationBox.count();
    final categoryNameBefore = harness.categoryName(1);
    final associationNameBefore = harness.associationName(1);

    await harness.initializeDatabase();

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

    expect(spanish.categories.length, english.categories.length);
    expect(
      spanish.categories.map((category) => category['id']).toList(),
      english.categories.map((category) => category['id']).toList(),
    );
    expect(
      spanish.categories.map((category) => category['photo']).toList(),
      english.categories.map((category) => category['photo']).toList(),
    );

    _assertNoDuplicateIds(spanish);
    _assertNoDuplicateNames(spanish);
    _assertMinAssociationsPerCategory(spanish, minPerCategory: 50);
  });

  testWidgets('Norwegian seed loads categories correctly', (
    tester,
  ) async {
    final norwegian = await _SeedFixture.load('no');

    expect(norwegian.categories.length, 19);
    expect(norwegian.categoryName(1), 'Historie');
    expect(norwegian.categoryName(2), 'Gjenstander');

    _assertNoDuplicateIds(norwegian);
    _assertNoDuplicateNames(norwegian);
    _assertMinAssociationsPerCategory(norwegian, minPerCategory: 50);
  });

  testWidgets('all seed files have no duplicate IDs or names', (
    tester,
  ) async {
    for (final lang in SupportedLanguage.codes) {
      final fixture = await _SeedFixture.load(lang);

      expect(
        fixture.categories.length,
        greaterThanOrEqualTo(19),
        reason: '$lang should have at least 19 categories',
      );
      expect(
        fixture.associations.length,
        greaterThanOrEqualTo(1500),
        reason: '$lang should have at least 1500 associations',
      );

      _assertNoDuplicateIds(fixture, language: lang);
      _assertNoDuplicateNames(fixture, language: lang);
      _assertMinAssociationsPerCategory(
        fixture,
        minPerCategory: 50,
        language: lang,
      );
    }
  });

  testWidgets('game-facing categories and associations stay in the same language', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.initializeDatabase();
    final catMap = harness.categoryMap;
    expect(harness.associationByBusinessId(1).toEntity(catMap).name, 'World War II');
    expect(harness.associationByBusinessId(1).toEntity(catMap).category.name, 'History');

    await harness.reseedForLanguageChange(language: 'de');

    final gameCandidates = await harness.associationsStorage
        .getUnansweredAssociations(
          language: harness.prefsService.language,
          limit: 10,
          categoryIds: const [1],
        );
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

    await harness.initializeDatabase();
    await harness.associationsStorage.addAnsweredAssociations(
      [1, 2],
      language: harness.prefsService.language,
    );

    await harness.reseedForLanguageChange(language: 'de');
    await harness.associationsStorage.addAnsweredAssociations(
      [1],
      language: harness.prefsService.language,
    );

    expect(harness.progressKeys(), unorderedEquals(['en:1', 'en:2', 'de:1']));

    await harness.reseedForLanguageChange(language: 'en');
    expect(harness.progressKeys(), unorderedEquals(['en:1', 'en:2', 'de:1']));

    await harness.reseedForLanguageChange(language: 'de');
    expect(harness.progressKeys(), unorderedEquals(['en:1', 'en:2', 'de:1']));
  });

  testWidgets('language reseed prunes stale answered IDs only for the active language', (
    tester,
  ) async {
    final harness = await _TestHarness.create(language: 'en');
    addTearDown(harness.dispose);

    await harness.initializeDatabase();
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

    await harness.reseedForLanguageChange(language: 'en');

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
        'data_version': DatabaseVersionStorageService.CURRENT_DATA_VERSION,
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

    await harness.initializeDatabase();

    expect(harness.progressKeys(), ['sr:2000']);
    expect(harness.versionManager.getSeededLanguage(), 'sr');
  });
}

void _assertNoDuplicateIds(_SeedFixture fixture, {String? language}) {
  final ids = fixture.associations.map((a) => a['id'] as int).toList();
  final seen = <int>{};
  final duplicates = <int>{};
  for (final id in ids) {
    if (!seen.add(id)) duplicates.add(id);
  }
  expect(
    duplicates,
    isEmpty,
    reason:
        '${language ?? "seed"} has duplicate association IDs: $duplicates',
  );
}

void _assertNoDuplicateNames(_SeedFixture fixture, {String? language}) {
  final names =
      fixture.associations.map((a) => a['name'] as String).toList();
  final seen = <String>{};
  final duplicates = <String>{};
  for (final name in names) {
    if (!seen.add(name)) duplicates.add(name);
  }
  expect(
    duplicates,
    isEmpty,
    reason:
        '${language ?? "seed"} has duplicate association names (${duplicates.length}): '
        '${duplicates.take(10).toList()}',
  );
}

void _assertMinAssociationsPerCategory(
  _SeedFixture fixture, {
  required int minPerCategory,
  String? language,
}) {
  final counts = <int, int>{};
  for (final a in fixture.associations) {
    final catId = a['categoryId'] as int;
    counts[catId] = (counts[catId] ?? 0) + 1;
  }
  final categoryIds =
      fixture.categories.map((c) => c['id'] as int).toSet();
  for (final catId in categoryIds) {
    expect(
      counts[catId] ?? 0,
      greaterThanOrEqualTo(minPerCategory),
      reason:
          '${language ?? "seed"} category $catId has ${counts[catId] ?? 0} '
          'associations, expected at least $minPerCategory',
    );
  }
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
    final prefsService = SettingsStorageService(prefs);
    await prefsService.init();

    final tempDir = await Directory.systemTemp.createTemp('associations_it_');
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

  /// The steps of `ChangeLanguage`, also for the current language.
  Future<void> reseedForLanguageChange({required String language}) async {
    await seedRepository.replaceData(language: language);
    await prefsService.setLanguage(language);
    await seedRepository.markSeeded(language: language);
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
