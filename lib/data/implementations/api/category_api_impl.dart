import '../../dtos/home/category_dto.dart';
import '../../interfaces/api/category_api.dart';
import '../local/app_database.dart';

class CategoryApiImpl implements CategoryApi {
  final AppDatabase _dbHelper;

  CategoryApiImpl({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  @override
  Future<void> insertCategory(CategoryDto categoryDto) async {
    final db = await _dbHelper.database;
    await db.insert('categories', categoryDto.toMap());
  }

  @override
  Future<List<CategoryDto>> getCategoriesByUserId(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'category_id DESC',
    );
    return maps.map((map) => CategoryDto.fromMap(map)).toList();
  }

  @override
  Future<void> deleteCategory(int categoryId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'categories',
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
  }

  @override
  Future<void> updateCategoryBudget(int categoryId, double newBudget) async {
    final db = await _dbHelper.database;
    await db.update(
      'categories',
      {'budget': newBudget},
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
  }
}
