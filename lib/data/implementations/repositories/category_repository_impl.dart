import '../../../domain/entities/category.dart';
import '../../interfaces/api/category_api.dart';
import '../../interfaces/mapper/category_mapper.dart';
import '../../interfaces/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryApi _categoryApi;
  final CategoryMapper _categoryMapper;

  CategoryRepositoryImpl(this._categoryApi, this._categoryMapper);

  @override
  Future<void> addCategory(int userId, String name, String icon, double budget) async {
    final dto = _categoryMapper.toCategoryDto(userId, name, icon, budget);
    await _categoryApi.insertCategory(dto);
  }

  @override
  Future<List<Category>> getCategoriesByUserId(int userId) async {
    final dtos = await _categoryApi.getCategoriesByUserId(userId);
    return dtos.map((dto) => _categoryMapper.toCategory(dto)).toList();
  }

  @override
  Future<void> deleteCategory(int categoryId) async {
    await _categoryApi.deleteCategory(categoryId);
  }

  @override
  Future<void> updateCategoryBudget(int categoryId, double newBudget) async {
    await _categoryApi.updateCategoryBudget(categoryId, newBudget);
  }
}
