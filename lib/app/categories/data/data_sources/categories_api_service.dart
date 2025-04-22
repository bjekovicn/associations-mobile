import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

import '/app/categories/data/models/category_model.dart';

part 'categories_api_service.g.dart';

@RestApi()
@lazySingleton
abstract class CategoriesApiService {
  @factoryMethod
  factory CategoriesApiService(Dio dio) = _CategoriesApiService;

  @GET('/categories/')
  Future<HttpResponse<List<CategoryModel>>> getAllCategories();
}
