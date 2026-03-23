import '../../../domain/entities/purchase.dart';
import '../../../domain/entities/receipt.dart';
import '../../dtos/home/purchase_dto.dart';
import '../../dtos/home/receipt_dto.dart';
import '../../interfaces/api/purchase_api.dart';
import '../../interfaces/api/receipt_api.dart';
import '../../interfaces/repositories/purchase_repository.dart';

class PurchaseRepositoryImpl implements PurchaseRepository {
  final PurchaseApi _purchaseApi;
  final ReceiptApi _receiptApi;

  PurchaseRepositoryImpl(this._purchaseApi, this._receiptApi);

  @override
  Future<int> addPurchase({
    required int itemId,
    required double actualPrice,
    required int quantity,
    String? storeName,
    String? note,
  }) async {
    final dto = PurchaseDto(
      itemId: itemId,
      actualPrice: actualPrice,
      quantity: quantity,
      purchaseDate: DateTime.now().toIso8601String(),
      storeName: storeName,
      note: note,
    );
    return await _purchaseApi.insertPurchase(dto);
  }

  @override
  Future<void> addReceipt({required int purchaseId, required String imagePath}) async {
    final dto = ReceiptDto(purchaseId: purchaseId, imagePath: imagePath);
    await _receiptApi.insertReceipt(dto);
  }

  @override
  Future<List<Purchase>> getAllPurchases() async {
    final dtos = await _purchaseApi.getAllPurchases();
    return dtos.map((d) => Purchase(
      id: d.purchaseId ?? 0,
      itemId: d.itemId,
      actualPrice: d.actualPrice,
      quantity: d.quantity,
      purchaseDate: d.purchaseDate,
      storeName: d.storeName,
      note: d.note,
    )).toList();
  }

  @override
  Future<List<Receipt>> getReceiptsByPurchaseId(int purchaseId) async {
    final dtos = await _receiptApi.getReceiptsByPurchaseId(purchaseId);
    return dtos.map((d) => Receipt(
      id: d.receiptId ?? 0,
      purchaseId: d.purchaseId,
      imagePath: d.imagePath,
    )).toList();
  }
}
