import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '/app/categories/data/models/category_model.dart';

part 'categories_api_service.g.dart';

@RestApi()
abstract class CategoriesApiService {
  factory CategoriesApiService(
    Dio dio, {
    String? baseUrl,
    ParseErrorLogger? errorLogger,
  }) = _CategoriesApiService;

  @GET('/categories')
  Future<HttpResponse<List<CategoryModel>>> getAllCategories();
}
