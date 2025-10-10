import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '/app/associations/data/models/association_model.dart';
import '/app/associations/data/models/association_report_request.dart';
import '/app/associations/data/models/bulk_association_history_request.dart';

part 'associations_api_service.g.dart';

@RestApi()
abstract class AssociationsApiService {
  factory AssociationsApiService(
    Dio dio, {
    String? baseUrl,
    ParseErrorLogger? errorLogger,
  }) = _AssociationsApiService;

  @GET('/associations/random')
  Future<HttpResponse<List<AssociationModel>>> getRandomAssociations();

  @GET('/associations/random')
  Future<HttpResponse<List<AssociationModel>>>
      getRandomAssociationsByCategories(
    @Query('categoryId') List<int>? categoryIds,
    @Header('userUuid') String userUuid,
  );

  @POST('/associations/answered/bulk')
  Future<HttpResponse<void>> addManyAssociationHistories(
    @Body() BulkAssociationHistoryRequest request,
  );

  @POST('/associations/report')
  Future<HttpResponse<void>> reportAssociation(
    @Body() AssociationReportRequest request,
  );
}
