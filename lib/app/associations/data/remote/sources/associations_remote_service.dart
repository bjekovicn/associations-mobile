import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '/app/associations/data/remote/models/association_history_remote_model.dart';
import '/app/associations/data/remote/models/association_remote_model.dart';
import '/app/associations/data/remote/models/association_report_remote_model.dart';

part 'associations_remote_service.g.dart';

@lazySingleton
@RestApi()
abstract class AssociationsRemoteService {
  @factoryMethod
  factory AssociationsRemoteService(Dio dio) = _AssociationsRemoteService;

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
