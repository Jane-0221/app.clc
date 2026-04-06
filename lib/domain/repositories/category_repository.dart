import '../models/ledger_models.dart';

abstract class CategoryRepository {
  Stream<List<CategoryItem>> watchCategories({CategoryType? type});
  Future<void> saveCategory(CategoryFormData input, {int? id});
  Future<void> archiveCategory(int id, bool archived);
}
