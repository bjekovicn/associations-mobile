import 'package:json_annotation/json_annotation.dart';

part 'association_history_request_model.g.dart';

@JsonSerializable()
class AssociationHistoryRequestModel {
  final String userUuid;

  @JsonKey(
    fromJson: _mapFromJson,
    toJson: _mapToJson,
  )
  final Map<int, bool> associations;

  AssociationHistoryRequestModel({
    required this.userUuid,
    required this.associations,
  });

  factory AssociationHistoryRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AssociationHistoryRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationHistoryRequestModelToJson(this);
}

Map<int, bool> _mapFromJson(Map<String, dynamic> json) =>
    json.map((key, value) => MapEntry(int.parse(key), value as bool));

Map<String, dynamic> _mapToJson(Map<int, bool> map) =>
    map.map((key, value) => MapEntry(key.toString(), value));
