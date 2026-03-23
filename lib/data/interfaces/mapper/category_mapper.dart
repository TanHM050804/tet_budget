import '../../../domain/entities/category.dart';
import '../../dtos/home/category_dto.dart';

abstract class CategoryMapper {
  Category toCategory(CategoryDto dto);
  CategoryDto toCategoryDto(int userId, String name, String icon, double budget);
}
