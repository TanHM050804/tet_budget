import '../../../domain/entities/shopping_item.dart';
import '../../interfaces/api/shopping_item_api.dart';
import '../../interfaces/mapper/shopping_item_mapper.dart';
import '../../interfaces/repositories/shopping_item_repository.dart';

class ShoppingItemRepositoryImpl implements ShoppingItemRepository {
  final ShoppingItemApi _api;
  final ShoppingItemMapper _mapper;

  ShoppingItemRepositoryImpl(this._api, this._mapper);

  @override
  Future<void> addItem({
    required int userId,
    required int categoryId,
    required String itemName,
    required double targetPrice,
    required int quantity,
    String? note,
  }) async {
    final dto = _mapper.toDto(
      userId: userId,
      categoryId: categoryId,
      itemName: itemName,
      targetPrice: targetPrice,
      quantity: quantity,
      note: note,
    );
    await _api.insertItem(dto);
  }

  @override
  Future<List<ShoppingItem>> getItemsByCategoryId(int categoryId) async {
    final dtos = await _api.getItemsByCategoryId(categoryId);
    return dtos.map((d) => _mapper.toEntity(d)).toList();
  }

  @override
  Future<List<ShoppingItem>> getItemsByUserId(int userId) async {
    final dtos = await _api.getItemsByUserId(userId);
    return dtos.map((d) => _mapper.toEntity(d)).toList();
  }

  @override
  Future<ShoppingItem?> getItemById(int itemId) async {
    final dto = await _api.getItemById(itemId);
    if (dto != null) return _mapper.toEntity(dto);
    return null;
  }

  @override
  Future<void> deleteItem(int itemId) async {
    await _api.deleteItem(itemId);
  }

  @override
  Future<void> updateItemStatus(int itemId, String status) async {
    await _api.updateItemStatus(itemId, status);
  }
}
