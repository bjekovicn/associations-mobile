import 'package:associations/core/config/supported_languages.dart';
import 'package:associations/core/error_handling/response_code.dart';
import 'package:associations/app/associations/data/local/sources/database_version_storage_service.dart';
import 'package:associations/app/settings/data/sources/settings_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DatabaseVersionStorageService', () {
    test('needsLanguageReseed returns true when seeded language differs from current', () async {
      SharedPreferences.setMockInitialValues({
        'seeded_language': 'en',
        'data_version': DatabaseVersionStorageService.CURRENT_DATA_VERSION,
        'database_seeded': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final manager = DatabaseVersionStorageService(prefs);

      expect(manager.needsLanguageReseed('de'), isTrue);
      expect(manager.needsLanguageReseed('sr'), isTrue);
      expect(manager.needsLanguageReseed('en'), isFalse);
      expect(manager.getSeededLanguage(), 'en');
    });

    test('needsDataUpdate returns true when stored version is below CURRENT_DATA_VERSION', () async {
      SharedPreferences.setMockInitialValues({
        'data_version': 1,
        'database_seeded': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final manager = DatabaseVersionStorageService(prefs);

      expect(manager.getCurrentVersion(), 1);
      expect(manager.needsDataUpdate(), isTrue);

      await manager.setCurrentVersion(DatabaseVersionStorageService.CURRENT_DATA_VERSION);
      expect(manager.needsDataUpdate(), isFalse);

      await manager.resetAllFlags();
      expect(manager.getCurrentVersion(), 0);
      expect(manager.isDatabaseSeeded(), isFalse);
      expect(manager.getSeededLanguage(), isNull);
    });
  });

  test('ResponseCode.fromStatusCode resolves known codes and falls back to defaultError', () {
    expect(ResponseCode.fromStatusCode(200), ResponseCode.success);
    expect(ResponseCode.fromStatusCode(404), ResponseCode.notFound);
    expect(ResponseCode.fromStatusCode(401), ResponseCode.unauthorized);
    expect(ResponseCode.fromStatusCode(403), ResponseCode.forbidden);
    expect(ResponseCode.fromStatusCode(500), ResponseCode.internalServerError);
    expect(ResponseCode.fromStatusCode(-6), ResponseCode.noInternetConnection);
    expect(ResponseCode.fromStatusCode(999), ResponseCode.defaultError);
    expect(ResponseCode.fromStatusCode(12345), ResponseCode.defaultError);
  });

  group('SupportedLanguage', () {
    test('normalize returns fallback for null, empty, and unknown codes', () {
      expect(SupportedLanguage.normalize(null), 'en');
      expect(SupportedLanguage.normalize(''), 'en');
      expect(SupportedLanguage.normalize('ja'), 'en');
    });

    test('normalize preserves all supported language codes', () {
      for (final lang in SupportedLanguage.values) {
        expect(
          SupportedLanguage.normalize(lang.code),
          lang.code,
          reason: '${lang.code} should be preserved',
        );
      }
    });

    test('fromCode returns correct enum value for all codes', () {
      for (final lang in SupportedLanguage.values) {
        expect(SupportedLanguage.fromCode(lang.code), lang);
      }
      expect(SupportedLanguage.fromCode('xyz'), isNull);
      expect(SupportedLanguage.fromCode(null), isNull);
      expect(SupportedLanguage.fromCode(''), isNull);
    });

    test('seedAssetPath follows naming convention for all languages', () {
      for (final lang in SupportedLanguage.values) {
        expect(
          lang.seedAssetPath,
          'assets/data/associations_seed_${lang.code}.json',
        );
      }
    });

    test('codes set contains all enum values', () {
      expect(
        SupportedLanguage.codes,
        SupportedLanguage.values.map((v) => v.code).toSet(),
      );
    });
  });

  group('SettingsStorageService', () {
    test('setLanguage accepts all supported languages and normalizes unsupported ones to English', () async {
      SharedPreferences.setMockInitialValues({
        'language': 'sr',
        'language_manually_selected': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsStorageService(prefs);
      await service.init();

      expect(service.language, 'sr');

      for (final lang in SupportedLanguage.values) {
        await service.setLanguage(lang.code);
        expect(service.language, lang.code, reason: '${lang.code} is supported and should be kept');
      }

      for (final unsupported in ['ja', 'zh', '', 'xyz']) {
        await service.setLanguage(unsupported);
        expect(
          service.language,
          SupportedLanguage.fallback.code,
          reason: '"$unsupported" is not supported, should fall back to ${SupportedLanguage.fallback.code}',
        );
      }
    });
  });
}
