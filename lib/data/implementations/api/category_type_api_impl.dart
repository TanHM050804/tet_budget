import '../../dtos/home/category_type_dto.dart';
import '../../interfaces/api/category_type_api.dart';
import '../local/app_database.dart';

class CategoryTypeApiImpl implements CategoryTypeApi {
  final AppDatabase _dbHelper;

  CategoryTypeApiImpl({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  @override
  Future<void> insertCategoryType(CategoryTypeDto dto) async {
    final db = await _dbHelper.database;
    await db.insert('custom_category_types', dto.toMap());
  }

  @override
  Future<List<CategoryTypeDto>> getCategoryTypesByUserId(int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'custom_category_types',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id ASC',
    );
    return maps.map((m) => CategoryTypeDto.fromMap(m)).toList();
  }

  @override
  Future<CategoryTypeDto?> findByNameAndUserId(String name, int userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'custom_category_types',
      where: 'name = ? AND user_id = ?',
      whereArgs: [name, userId],
    );
    if (maps.isNotEmpty) return CategoryTypeDto.fromMap(maps.first);
    return null;
  }

  @override
  Future<void> deleteCategoryType(int id) async {
    final db = await _dbHelper.database;
    await db.delete('custom_category_types', where: 'id = ?', whereArgs: [id]);
  }
}
