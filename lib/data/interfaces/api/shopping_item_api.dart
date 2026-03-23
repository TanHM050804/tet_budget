import '../../dtos/home/shopping_item_dto.dart';

abstract class ShoppingItemApi {
  Future<void> insertItem(ShoppingItemDto dto);
  Future<List<ShoppingItemDto>> getItemsByCategoryId(int categoryId);
  Future<List<ShoppingItemDto>> getItemsByUserId(int userId);
  Future<ShoppingItemDto?> getItemById(int itemId);
  Future<void> deleteItem(int itemId);
  Future<void> updateItemStatus(int itemId, String status);
}
