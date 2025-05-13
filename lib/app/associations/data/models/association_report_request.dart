import 'package:json_annotation/json_annotation.dart';

part 'association_report_request.g.dart';

@JsonSerializable()
class AssociationReportRequest {
  final int associationId;
  final String comment;

  AssociationReportRequest({
    required this.associationId,
    required this.comment,
  });

  factory AssociationReportRequest.fromJson(Map<String, dynamic> json) =>
      _$AssociationReportRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationReportRequestToJson(this);
}
