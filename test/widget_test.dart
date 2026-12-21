import 'package:associations/app/associations/data/local/migrations/answered_progress_migration.dart';
import 'package:associations/app/associations/data/local/models/answered_association_local_model.dart';
import 'package:associations/app/settings/data/sources/settings_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('legacy Serbian history is backfilled into the Serbian namespace', () {
    final migrated = AnsweredProgressMigration.backfillLanguage([
      AnsweredAssociationLocalModel(
        objectBoxId: 1,
        associationBusinessId: 2000,
        languageCode: '',
      ),
      AnsweredAssociationLocalModel(
        objectBoxId: 2,
        associationBusinessId: 2000,
        languageCode: 'sr',
      ),
    ], 'sr');

    expect(migrated, hasLength(1));
    expect(migrated.single.languageCode, 'sr');
    expect(migrated.single.associationBusinessId, 2000);
    expect(migrated.single.progressKey, 'sr:2000');
  });

  test('same numeric IDs in different languages stay isolated', () {
    final upgraded = AnsweredProgressMigration.backfillLanguage([
      AnsweredAssociationLocalModel(
        associationBusinessId: 2000,
        languageCode: '',
      ),
    ], 'sr');

    final switched = [
      ...upgraded,
      AnsweredAssociationLocalModel(
        associationBusinessId: 1,
        languageCode: 'en',
      ),
      AnsweredAssociationLocalModel(
        associationBusinessId: 1,
        languageCode: 'de',
      ),
    ];

    expect(switched.map((item) => item.progressKey).toSet(), {
      'sr:2000',
      'en:1',
      'de:1',
    });

    final prunedEnglish = AnsweredProgressMigration.pruneForLanguage(
      switched,
      language: 'en',
      validAssociationIds: {1, 2, 3},
    );
    expect(prunedEnglish, hasLength(3));

    final prunedGerman = AnsweredProgressMigration.pruneForLanguage(
      prunedEnglish,
      language: 'de',
      validAssociationIds: {1, 2, 3},
    );
    expect(prunedGerman, hasLength(3));
  });

  test('stored language is preserved even when not manually selected', () async {
    SharedPreferences.setMockInitialValues({
      'language': 'sr',
      'language_manually_selected': false,
    });
    final prefs = await SharedPreferences.getInstance();
    final prefsService = SettingsStorageService(prefs);
    await prefsService.init();

    expect(prefsService.language, 'sr');
  });
}
