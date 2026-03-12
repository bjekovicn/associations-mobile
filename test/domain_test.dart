import 'package:associations/app/associations/domain/entities/association_answers_collector.dart';
import 'package:associations/app/associations/domain/entities/association_entity.dart';
import 'package:associations/app/categories/domain/entities/category_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final category = CategoryEntity(id: 1, name: 'History', photo: 'history.png');

  group('AssociationAnswersCollector', () {
    test('tracks correct and incorrect answers with formatted map keyed by entity id', () {
      final collector = AssociationAnswersCollector();
      final a1 = AssociationEntity(id: 10, name: 'WWII', category: category);
      final a2 = AssociationEntity(id: 20, name: 'Napoleon', category: category);
      final a3 = AssociationEntity(id: 30, name: 'Cleopatra', category: category);

      expect(collector.isEmpty(), isTrue);

      collector.addCorrect(a1);
      collector.addIncorrect(a2);
      collector.addCorrect(a3);

      expect(collector.isEmpty(), isFalse);
      expect(collector.answersMap, {a1: true, a2: false, a3: true});
      expect(collector.answersFormattedMap, {10: true, 20: false, 30: true});

      collector.addIncorrect(a1);
      expect(collector.answersFormattedMap[10], isFalse,
          reason: 'Re-answering the same association should overwrite');

      collector.clear();
      expect(collector.isEmpty(), isTrue);
      expect(collector.answersFormattedMap, isEmpty);
    });
  });

  group('AssociationEntity', () {
    test('equality is determined solely by id', () {
      final a = AssociationEntity(id: 5, name: 'Physics', category: category);
      final sameId = AssociationEntity(
        id: 5,
        name: 'Completely Different',
        category: CategoryEntity(id: 99, name: 'Other', photo: null),
      );
      final differentId = AssociationEntity(id: 6, name: 'Physics', category: category);

      expect(a, equals(sameId));
      expect(a.hashCode, sameId.hashCode);
      expect(a, isNot(equals(differentId)));
    });
  });

  group('CategoryEntity', () {
    test('copyWith preserves unchanged fields and updates only specified ones', () {
      final original = CategoryEntity(
        id: 1,
        name: 'Sport',
        photo: 'sport.png',
        isSelected: false,
      );

      final toggled = original.copyWith(isSelected: true);
      expect(toggled.id, 1);
      expect(toggled.name, 'Sport');
      expect(toggled.photo, 'sport.png');
      expect(toggled.isSelected, isTrue);

      final renamed = original.copyWith(name: 'Music', photo: 'music.png');
      expect(renamed.id, 1);
      expect(renamed.name, 'Music');
      expect(renamed.photo, 'music.png');
      expect(renamed.isSelected, isFalse);
    });
  });
}
