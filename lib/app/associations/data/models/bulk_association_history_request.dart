import 'package:json_annotation/json_annotation.dart';

part 'bulk_association_history_request.g.dart';

@JsonSerializable()
class BulkAssociationHistoryRequest {
  final String userUuid;

  @JsonKey(
    fromJson: _mapFromJson,
    toJson: _mapToJson,
  )
  final Map<int, bool> associations;

  BulkAssociationHistoryRequest({
    required this.userUuid,
    required this.associations,
  });

  factory BulkAssociationHistoryRequest.fromJson(Map<String, dynamic> json) =>
      _$BulkAssociationHistoryRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BulkAssociationHistoryRequestToJson(this);
}

Map<int, bool> _mapFromJson(Map<String, dynamic> json) =>
    json.map((key, value) => MapEntry(int.parse(key), value as bool));

Map<String, dynamic> _mapToJson(Map<int, bool> map) =>
    map.map((key, value) => MapEntry(key.toString(), value));
