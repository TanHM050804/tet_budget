import '../../dtos/home/purchase_dto.dart';
import '../../interfaces/api/purchase_api.dart';
import '../local/app_database.dart';

class PurchaseApiImpl implements PurchaseApi {
  final AppDatabase _dbHelper;

  PurchaseApiImpl({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  @override
  Future<int> insertPurchase(PurchaseDto dto) async {
    final db = await _dbHelper.database;
    return await db.insert('purchases', dto.toMap());
  }

  @override
  Future<List<PurchaseDto>> getAllPurchases() async {
    final db = await _dbHelper.database;
    final maps = await db.query('purchases', orderBy: 'purchase_id DESC');
    return maps.map((m) => PurchaseDto.fromMap(m)).toList();
  }

  @override
  Future<List<PurchaseDto>> getPurchasesByItemId(int itemId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'purchases',
      where: 'item_id = ?',
      whereArgs: [itemId],
      orderBy: 'purchase_id DESC',
    );
    return maps.map((m) => PurchaseDto.fromMap(m)).toList();
  }
}
