import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '/app/associations/data/models/association_model.dart';

part 'associations_api_service.g.dart';

@RestApi()
@lazySingleton
abstract class AssociationsApiService {
  @factoryMethod
  factory AssociationsApiService(Dio dio) = _AssociationsApiService;

  @GET('/associations/random')
  Future<HttpResponse<List<AssociationModel>>> getRandomAssociations();

  @GET('/associations/random')
  Future<HttpResponse<List<AssociationModel>>>
      getRandomAssociationsByCategories(
    @Query('count') int count,
    @Query('categoryId') List<int>? categoryIds,
    @Header('userUuid') String userUuid,
  );
}
