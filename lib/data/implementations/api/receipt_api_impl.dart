import '../../dtos/home/receipt_dto.dart';
import '../../interfaces/api/receipt_api.dart';
import '../local/app_database.dart';

class ReceiptApiImpl implements ReceiptApi {
  final AppDatabase _dbHelper;

  ReceiptApiImpl({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  @override
  Future<void> insertReceipt(ReceiptDto dto) async {
    final db = await _dbHelper.database;
    await db.insert('receipts', dto.toMap());
  }

  @override
  Future<List<ReceiptDto>> getReceiptsByPurchaseId(int purchaseId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'receipts',
      where: 'purchase_id = ?',
      whereArgs: [purchaseId],
    );
    return maps.map((m) => ReceiptDto.fromMap(m)).toList();
  }
}
