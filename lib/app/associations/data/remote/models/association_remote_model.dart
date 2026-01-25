import 'package:json_annotation/json_annotation.dart';

part 'association_remote_model.g.dart';

@JsonSerializable()
class AssociationRemoteModel {
  final int id;
  final String name;
  final String? description;
  final String categoryName;

  AssociationRemoteModel({
    required this.id,
    required this.name,
    this.description,
    required this.categoryName,
  });

  factory AssociationRemoteModel.fromJson(Map<String, dynamic> json) =>
      _$AssociationRemoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationRemoteModelToJson(this);
}
