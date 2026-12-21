import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '/app/categories/data/remote/models/category_remote_model.dart';

part 'categories_remote_service.g.dart';

@lazySingleton
@RestApi()
abstract class CategoriesRemoteService {
  @factoryMethod
  factory CategoriesRemoteService(Dio dio) = _CategoriesRemoteService;

  @GET('/categories')
  Future<HttpResponse<List<CategoryRemoteModel>>> getAllCategories();
}
