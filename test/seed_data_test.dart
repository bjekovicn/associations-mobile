import 'dart:convert';
import 'dart:io';

import 'package:associations/core/config/supported_languages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in SupportedLanguage.values) {
    group('seed data (${language.code})', () {
      late Map<String, dynamic> data;

      setUpAll(() {
        data = json.decode(File(language.seedAssetPath).readAsStringSync())
            as Map<String, dynamic>;
      });

      test('association ids are unique', () {
        final ids = (data['associations'] as List).map((a) => a['id']).toList();

        expect(ids.toSet().length, ids.length);
      });

      test('every association points to an existing category', () {
        final categoryIds =
            (data['categories'] as List).map((c) => c['id']).toSet();

        for (final association in data['associations'] as List) {
          expect(
            categoryIds,
            contains(association['categoryId']),
            reason: 'association ${association['id']} ${association['name']}',
          );
        }
      });

      test('association names are not blank', () {
        for (final association in data['associations'] as List) {
          expect((association['name'] as String).trim(), isNotEmpty);
        }
      });
    });
  }

  test('serbian reported corrections are applied', () {
    final data = json.decode(
      File(SupportedLanguage.sr.seedAssetPath).readAsStringSync(),
    ) as Map<String, dynamic>;
    final byId = {
      for (final a in data['associations'] as List) a['id'] as int: a,
    };

    expect(byId[3910]['name'], 'Maska za kiseonik');
    expect(byId[2375]['name'], 'Farska ostrva');
    expect(byId[4238]['categoryId'], 12);
    expect(byId.containsKey(3766), isFalse);
    expect(byId.containsKey(4488), isFalse);
  });
}
