import '../../../domain/entities/category.dart';
import '../../dtos/home/category_dto.dart';
import '../../interfaces/mapper/category_mapper.dart';

class CategoryMapperImpl implements CategoryMapper {
  @override
  Category toCategory(CategoryDto dto) {
    return Category(
      id: dto.categoryId ?? 0,
      userId: dto.userId,
      name: dto.name,
      icon: dto.icon,
      budget: dto.budget,
    );
  }

  @override
  CategoryDto toCategoryDto(int userId, String name, String icon, double budget) {
    return CategoryDto(
      userId: userId,
      name: name,
      icon: icon,
      budget: budget,
    );
  }
}
