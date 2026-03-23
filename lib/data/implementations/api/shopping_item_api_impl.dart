import '../../dtos/home/shopping_item_dto.dart';
import '../../interfaces/api/shopping_item_api.dart';
import '../local/app_database.dart';

class ShoppingItemApiImpl implements ShoppingItemApi {
  final AppDatabase _dbHelper;

  ShoppingItemApiImpl({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  @override
  Future<void> insertItem(ShoppingItemDto dto) async {
    final db = await _dbHelper.database;
    await db.insert('shopping_items', dto.toMap());
  }

  @override
  Future<List<ShoppingItemDto>> getItemsByCategoryId(int categoryId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'shopping_items',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'item_id DESC',
    );
    return maps.map((m) => ShoppingItemDto.fromMap(m)).toList();
  }

  @override
  Future<List<ShoppingItemDto>> getItemsByUserId(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'shopping_items',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'item_id DESC',
    );
    return maps.map((m) => ShoppingItemDto.fromMap(m)).toList();
  }

  @override
  Future<ShoppingItemDto?> getItemById(int itemId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'shopping_items',
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
    if (maps.isNotEmpty) return ShoppingItemDto.fromMap(maps.first);
    return null;
  }

  @override
  Future<void> deleteItem(int itemId) async {
    final db = await _dbHelper.database;
    await db.delete('shopping_items', where: 'item_id = ?', whereArgs: [itemId]);
  }

  @override
  Future<void> updateItemStatus(int itemId, String status) async {
    final db = await _dbHelper.database;
    await db.update(
      'shopping_items',
      {'status': status},
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
  }
}
