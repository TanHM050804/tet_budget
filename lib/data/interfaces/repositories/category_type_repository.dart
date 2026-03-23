abstract class CategoryTypeRepository {
  Future<void> addCategoryType(int userId, String name, String icon);
  Future<List<Map<String, String>>> getCategoryTypesByUserId(int userId);
  Future<bool> isDuplicate(String name, int userId);
  Future<void> deleteCategoryType(int id);
}
