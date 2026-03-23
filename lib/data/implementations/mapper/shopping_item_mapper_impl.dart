import '../../../domain/entities/shopping_item.dart';
import '../../dtos/home/shopping_item_dto.dart';
import '../../interfaces/mapper/shopping_item_mapper.dart';

class ShoppingItemMapperImpl implements ShoppingItemMapper {
  @override
  ShoppingItem toEntity(ShoppingItemDto dto) {
    return ShoppingItem(
      id: dto.itemId ?? 0,
      userId: dto.userId,
      categoryId: dto.categoryId,
      itemName: dto.itemName,
      targetPrice: dto.targetPrice,
      quantity: dto.quantity,
      note: dto.note,
      status: dto.status,
      createdAt: dto.createdAt,
    );
  }

  @override
  ShoppingItemDto toDto({
    required int userId,
    required int categoryId,
    required String itemName,
    required double targetPrice,
    required int quantity,
    String? note,
  }) {
    return ShoppingItemDto(
      userId: userId,
      categoryId: categoryId,
      itemName: itemName,
      targetPrice: targetPrice,
      quantity: quantity,
      note: note,
      createdAt: DateTime.now().toIso8601String(),
    );
  }
}
