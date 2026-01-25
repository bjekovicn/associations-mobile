import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '/app/categories/data/remote/models/category_remote_model.dart';

part 'categories_remote_service.g.dart';

@RestApi()
abstract class CategoriesRemoteService {
  factory CategoriesRemoteService(
    Dio dio, {
    String? baseUrl,
    ParseErrorLogger? errorLogger,
  }) = _CategoriesRemoteService;

  @GET('/categories')
  Future<HttpResponse<List<CategoryRemoteModel>>> getAllCategories();
}
