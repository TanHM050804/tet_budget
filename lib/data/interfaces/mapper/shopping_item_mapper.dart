import '../../../domain/entities/shopping_item.dart';
import '../../dtos/home/shopping_item_dto.dart';

abstract class ShoppingItemMapper {
  ShoppingItem toEntity(ShoppingItemDto dto);
  ShoppingItemDto toDto({
    required int userId,
    required int categoryId,
    required String itemName,
    required double targetPrice,
    required int quantity,
    String? note,
  });
}
