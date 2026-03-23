import '../../dtos/home/category_dto.dart';

abstract class CategoryApi {
  Future<void> insertCategory(CategoryDto categoryDto);
  Future<List<CategoryDto>> getCategoriesByUserId(int userId);
  Future<void> deleteCategory(int categoryId);
  Future<void> updateCategoryBudget(int categoryId, double newBudget);
}
