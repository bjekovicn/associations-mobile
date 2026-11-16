import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';
import '/app/categories/data/local/models/category_local_model.dart';

@lazySingleton
class CategoriesLocalService {
  final Box<CategoryLocalModel> _categoryBox;

  CategoriesLocalService(Store store)
      : _categoryBox = store.box<CategoryLocalModel>();

  Future<List<CategoryLocalModel>> getAllCategories() async {
    return _categoryBox.getAll();
  }
}
