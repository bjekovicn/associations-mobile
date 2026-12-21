import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '/app/associations/data/models/category_remote_model.dart';

part 'categories_api_service.g.dart';

@lazySingleton
@RestApi()
abstract class CategoriesApiService {
  @factoryMethod
  factory CategoriesApiService(Dio dio) = _CategoriesApiService;

  @GET('/categories')
  Future<HttpResponse<List<CategoryRemoteModel>>> getAllCategories();
}
