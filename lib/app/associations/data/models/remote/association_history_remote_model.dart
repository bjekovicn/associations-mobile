import 'package:json_annotation/json_annotation.dart';

part 'association_history_remote_model.g.dart';

@JsonSerializable()
class AssociationHistoryRemoteModel {
  final String userUuid;

  @JsonKey(
    fromJson: _mapFromJson,
    toJson: _mapToJson,
  )
  final Map<int, bool> associations;

  AssociationHistoryRemoteModel({
    required this.userUuid,
    required this.associations,
  });

  factory AssociationHistoryRemoteModel.fromJson(Map<String, dynamic> json) =>
      _$AssociationHistoryRemoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationHistoryRemoteModelToJson(this);
}

Map<int, bool> _mapFromJson(Map<String, dynamic> json) =>
    json.map((key, value) => MapEntry(int.parse(key), value as bool));

Map<String, dynamic> _mapToJson(Map<int, bool> map) =>
    map.map((key, value) => MapEntry(key.toString(), value));
