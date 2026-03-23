import '../../../domain/entities/category.dart';

abstract class CategoryRepository {
  Future<void> addCategory(int userId, String name, String icon, double budget);
  Future<List<Category>> getCategoriesByUserId(int userId);
  Future<void> deleteCategory(int categoryId);
  Future<void> updateCategoryBudget(int categoryId, double newBudget);
}
