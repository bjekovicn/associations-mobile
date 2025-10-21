import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '/app/associations/data/models/remote/association_history_remote_model.dart';
import '/app/associations/data/models/remote/association_remote_model.dart';
import '/app/associations/data/models/remote/association_report_remote_model.dart';

part 'associations_remote_service.g.dart';

@RestApi()
abstract class AssociationsRemoteService {
  factory AssociationsRemoteService(
    Dio dio, {
    String? baseUrl,
    ParseErrorLogger? errorLogger,
  }) = _AssociationsRemoteService;

  @GET('/associations/random')
  Future<HttpResponse<List<AssociationRemoteModel>>> getRandomAssociations();

  @GET('/associations/random')
  Future<HttpResponse<List<AssociationRemoteModel>>>
      getRandomAssociationsByCategories(
    @Query('categoryId') List<int>? categoryIds,
    @Header('userUuid') String userUuid,
  );

  @POST('/associations/answered/bulk')
  Future<HttpResponse<void>> addManyAssociationHistories(
    @Body() AssociationHistoryRemoteModel request,
  );

  @POST('/associations/report')
  Future<HttpResponse<void>> reportAssociation(
    @Body() AssociationReportRemoteModel request,
  );
}
