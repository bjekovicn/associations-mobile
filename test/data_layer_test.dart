import 'package:associations/app/associations/data/mappers/association_local_mapper.dart';
import 'package:associations/app/associations/data/models/answered_association_local_model.dart';
import 'package:associations/app/associations/domain/entities/association_entity.dart';
import 'package:associations/app/associations/data/mappers/category_local_mapper.dart';
import 'package:associations/app/associations/data/models/category_local_model.dart';
import 'package:associations/app/associations/domain/entities/category_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CategoryLocalModel.toEntity maps businessId, name, and photo', () {
    final model = CategoryLocalModel(
      businessId: 7,
      name: 'Geography',
      photo: 'geo.png',
    );

    final entity = model.toEntity();

    expect(entity.id, 7);
    expect(entity.name, 'Geography');
    expect(entity.photo, 'geo.png');
  });

  test('AssociationEntity.toModel maps all fields including description', () {
    final category = CategoryEntity(id: 3, name: 'Music', photo: null);
    final entity = AssociationEntity(
      id: 42,
      name: 'Beethoven',
      category: category,
      description: 'German composer',
    );

    final localModel = entity.toModel();

    expect(localModel.businessId, 42);
    expect(localModel.name, 'Beethoven');
    expect(localModel.categoryId, 3);
    expect(localModel.description, 'German composer');
    expect(localModel.objectBoxId, 0);
  });

  test('AnsweredAssociationLocalModel.progressKey encodes language:id pair', () {
    final model = AnsweredAssociationLocalModel(
      associationBusinessId: 123,
      languageCode: 'de',
    );

    expect(model.progressKey, 'de:123');

    expect(
      AnsweredAssociationLocalModel.buildProgressKey('en', 456),
      'en:456',
    );

    final emptyLang = AnsweredAssociationLocalModel(
      associationBusinessId: 1,
      languageCode: '',
    );
    expect(emptyLang.progressKey, ':1');
  });
}
