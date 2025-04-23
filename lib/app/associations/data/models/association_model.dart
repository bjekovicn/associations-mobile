import 'package:json_annotation/json_annotation.dart';

part 'association_model.g.dart';

@JsonSerializable()
class AssociationModel {
  final int id;
  final String name;
  final String? description;
  final String categoryName;

  AssociationModel({
    required this.id,
    required this.name,
    this.description,
    required this.categoryName,
  });

  factory AssociationModel.fromJson(Map<String, dynamic> json) =>
      _$AssociationModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationModelToJson(this);
}
