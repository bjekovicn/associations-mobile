import 'package:injectable/injectable.dart';
import 'package:objectbox/objectbox.dart';
import '/app/associations/data/models/category_local_model.dart';

@lazySingleton
class CategoriesStorageService {
  final Box<CategoryLocalModel> _categoryBox;

  CategoriesStorageService(Store store)
      : _categoryBox = store.box<CategoryLocalModel>();

  Future<List<CategoryLocalModel>> getAllCategories() async {
    return _categoryBox.getAll();
  }
}
