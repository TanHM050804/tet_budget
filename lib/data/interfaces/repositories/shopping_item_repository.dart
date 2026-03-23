import '../../../domain/entities/shopping_item.dart';

abstract class ShoppingItemRepository {
  Future<void> addItem({
    required int userId,
    required int categoryId,
    required String itemName,
    required double targetPrice,
    required int quantity,
    String? note,
  });
  Future<List<ShoppingItem>> getItemsByCategoryId(int categoryId);
  Future<List<ShoppingItem>> getItemsByUserId(int userId);
  Future<ShoppingItem?> getItemById(int itemId);
  Future<void> deleteItem(int itemId);
  Future<void> updateItemStatus(int itemId, String status);
}
