import '../../dtos/home/category_type_dto.dart';
import '../../interfaces/api/category_type_api.dart';
import '../../interfaces/repositories/category_type_repository.dart';

class CategoryTypeRepositoryImpl implements CategoryTypeRepository {
  final CategoryTypeApi _api;

  CategoryTypeRepositoryImpl(this._api);

  @override
  Future<void> addCategoryType(int userId, String name, String icon) async {
    final dto = CategoryTypeDto(userId: userId, name: name, icon: icon);
    await _api.insertCategoryType(dto);
  }

  @override
  Future<List<Map<String, String>>> getCategoryTypesByUserId(int userId) async {
    final dtos = await _api.getCategoryTypesByUserId(userId);
    return dtos.map((d) => {
      'id': d.id.toString(),
      'name': d.name,
      'icon': d.icon,
    }).toList();
  }

  @override
  Future<bool> isDuplicate(String name, int userId) async {
    final existing = await _api.findByNameAndUserId(name, userId);
    return existing != null;
  }

  @override
  Future<void> deleteCategoryType(int id) async {
    await _api.deleteCategoryType(id);
  }
}
