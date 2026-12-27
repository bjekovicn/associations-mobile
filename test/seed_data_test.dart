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

      test('every category photo exists', () {
        for (final category in data['categories'] as List) {
          expect(
            File(category['photo'] as String).existsSync(),
            isTrue,
            reason: category['name'] as String,
          );
        }
      });

      test('half of the categories are opened with an ad', () {
        final categories = data['categories'] as List;
        final locked = categories.where((c) => c['needsUnlock'] == true);

        expect(locked, hasLength(categories.length ~/ 2));
      });

      test('association names are not blank', () {
        for (final association in data['associations'] as List) {
          expect((association['name'] as String).trim(), isNotEmpty);
        }
      });

      test('no placeholder names reach the players', () {
        final placeholders = (data['associations'] as List)
            .map((a) => a['name'] as String)
            .where((name) => RegExp(
                  r'placeholder|lorem ipsum|\btodo\b|\btbd\b',
                  caseSensitive: false,
                ).hasMatch(name))
            .toList();

        expect(placeholders, isEmpty);
      });

      // Serbian is excluded: its older data repeats some names on purpose
      // in different categories.
      if (language != SupportedLanguage.sr) {
        test('association names are unique', () {
          final seen = <String>{};
          final duplicates = (data['associations'] as List)
              .map((a) => (a['name'] as String).trim().toLowerCase())
              .where((name) => !seen.add(name))
              .toList();

          expect(duplicates, isEmpty);
        });

        test('every category has at least 170 associations', () {
          final counts = <int, int>{};
          for (final association in data['associations'] as List) {
            final categoryId = association['categoryId'] as int;
            counts[categoryId] = (counts[categoryId] ?? 0) + 1;
          }

          for (final category in data['categories'] as List) {
            expect(
              counts[category['id']] ?? 0,
              greaterThanOrEqualTo(170),
              reason: category['name'] as String,
            );
          }
        });
      }
    });
  }

  test('serbian law category has 491 unique associations', () {
    final data = json.decode(
      File(SupportedLanguage.sr.seedAssetPath).readAsStringSync(),
    ) as Map<String, dynamic>;
    final law = (data['categories'] as List)
        .singleWhere((category) => category['name'] == 'Pravo');
    final names = (data['associations'] as List)
        .where((a) => a['categoryId'] == law['id'])
        .map((a) => (a['name'] as String).toLowerCase())
        .toList();

    expect(names, hasLength(491));
    expect(names.toSet(), hasLength(491));
  });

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
