import '../../dtos/home/price_check_dto.dart';
import '../../interfaces/api/price_check_api.dart';
import '../local/app_database.dart';

class PriceCheckApiImpl implements PriceCheckApi {
  final AppDatabase _dbHelper;

  PriceCheckApiImpl({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  @override
  Future<void> insertPriceCheck(PriceCheckDto dto) async {
    final db = await _dbHelper.database;
    await db.insert('price_checks', dto.toMap());
  }

  @override
  Future<PriceCheckDto?> getLatestPriceCheck(int itemId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'price_checks',
      where: 'item_id = ?',
      whereArgs: [itemId],
      orderBy: 'check_id DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) return PriceCheckDto.fromMap(maps.first);
    return null;
  }

  @override
  Future<List<PriceCheckDto>> getPriceChecksByItemId(int itemId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'price_checks',
      where: 'item_id = ?',
      whereArgs: [itemId],
      orderBy: 'check_id DESC',
    );
    return maps.map((m) => PriceCheckDto.fromMap(m)).toList();
  }
}
