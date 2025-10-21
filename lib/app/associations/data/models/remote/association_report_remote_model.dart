import 'package:json_annotation/json_annotation.dart';

part 'association_report_remote_model.g.dart';

@JsonSerializable()
class AssociationReportRemoteModel {
  final int associationId;
  final String comment;

  AssociationReportRemoteModel({
    required this.associationId,
    required this.comment,
  });

  factory AssociationReportRemoteModel.fromJson(Map<String, dynamic> json) =>
      _$AssociationReportRemoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationReportRemoteModelToJson(this);
}
