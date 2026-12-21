import 'package:json_annotation/json_annotation.dart';

part 'association_report_request_model.g.dart';

@JsonSerializable()
class AssociationReportRequestModel {
  final int associationId;
  final String comment;

  AssociationReportRequestModel({
    required this.associationId,
    required this.comment,
  });

  factory AssociationReportRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AssociationReportRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationReportRequestModelToJson(this);
}
