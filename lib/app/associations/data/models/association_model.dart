import 'package:freezed_annotation/freezed_annotation.dart';

part 'association_model.freezed.dart';
part 'association_model.g.dart';

@freezed
class AssociationModel with _$AssociationModel {
  const factory AssociationModel({
    required int id,
    required String name,
    required String? description,
    required String categoryName,
  }) = _AssociationModel;

  factory AssociationModel.fromJson(Map<String, Object?> json) =>
      _$AssociationModelFromJson(json);
}
