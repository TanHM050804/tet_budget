import '../../dtos/home/category_type_dto.dart';

abstract class CategoryTypeApi {
  Future<void> insertCategoryType(CategoryTypeDto dto);
  Future<List<CategoryTypeDto>> getCategoryTypesByUserId(int userId);
  Future<CategoryTypeDto?> findByNameAndUserId(String name, int userId);
  Future<void> deleteCategoryType(int id);
}
