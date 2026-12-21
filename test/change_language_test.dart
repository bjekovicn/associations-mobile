import 'package:associations/app/associations/domain/logic/change_language.dart';
import 'package:associations/app/associations/domain/repositories/seed_repository.dart';
import 'package:associations/app/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSettings implements SettingsRepository {
  _FakeSettings(this.steps);

  final List<String> steps;

  @override
  String language = 'sr';

  @override
  Future<void> setLanguage(String language) async {
    steps.add('setting $language');
    this.language = language;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSeed implements SeedRepository {
  _FakeSeed(this.steps);

  final List<String> steps;
  bool broken = false;

  @override
  Future<void> initialize({required String language}) async {}

  @override
  Future<void> replaceData({required String language}) async {
    if (broken) {
      throw StateError('no data');
    }
    steps.add('data $language');
  }

  @override
  Future<void> markSeeded({required String language}) async =>
      steps.add('mark $language');
}

void main() {
  late List<String> steps;
  late _FakeSettings settings;
  late _FakeSeed seed;
  late ChangeLanguage changeLanguage;

  setUp(() {
    steps = [];
    settings = _FakeSettings(steps);
    seed = _FakeSeed(steps);
    changeLanguage = ChangeLanguage(settings, seed);
  });

  test('replaces the words, then the setting, then marks the database',
      () async {
    await changeLanguage('de');

    expect(steps, ['data de', 'setting de', 'mark de']);
  });

  test('the current language changes nothing', () async {
    await changeLanguage('sr');

    expect(steps, isEmpty);
  });

  test('keeps the old language when the words cannot be replaced', () async {
    seed.broken = true;

    await expectLater(changeLanguage('de'), throwsStateError);

    expect(settings.language, 'sr');
    expect(steps, isEmpty);
  });
}
