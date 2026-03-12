import 'package:associations/core/enumerations/response_codes.dart';
import 'package:associations/core/storage/database_version_manager.dart';
import 'package:associations/core/storage/shared_preferences_module.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DatabaseVersionManager', () {
    test('needsLanguageReseed returns true when seeded language differs from current', () async {
      SharedPreferences.setMockInitialValues({
        'seeded_language': 'en',
        'data_version': DatabaseVersionManager.CURRENT_DATA_VERSION,
        'database_seeded': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final manager = DatabaseVersionManager(prefs);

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
      final manager = DatabaseVersionManager(prefs);

      expect(manager.getCurrentVersion(), 1);
      expect(manager.needsDataUpdate(), isTrue);

      await manager.setCurrentVersion(DatabaseVersionManager.CURRENT_DATA_VERSION);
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

  group('SharedPreferencesService', () {
    test('setLanguage accepts all supported languages and normalizes unsupported ones to English', () async {
      SharedPreferences.setMockInitialValues({
        'language': 'sr',
        'language_manually_selected': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final service = SharedPreferencesService(prefs);
      await service.init();

      expect(service.language, 'sr');

      for (final lang in ['en', 'de', 'sr', 'es', 'no', 'fr', 'it']) {
        await service.setLanguage(lang);
        expect(service.language, lang, reason: '$lang is supported and should be kept');
      }

      await service.setLanguage('ja');
      expect(service.language, 'en', reason: 'Japanese is not supported, should fall back to English');

      await service.setLanguage('zh');
      expect(service.language, 'en', reason: 'Chinese is not supported, should fall back to English');

      await service.setLanguage('');
      expect(service.language, 'en', reason: 'Empty string is not supported');

      await service.setLanguage('xyz');
      expect(service.language, 'en', reason: 'Random code is not supported');
    });
  });
}
