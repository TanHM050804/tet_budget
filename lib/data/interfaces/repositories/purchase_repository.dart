import '../../../domain/entities/purchase.dart';
import '../../../domain/entities/receipt.dart';

abstract class PurchaseRepository {
  Future<int> addPurchase({
    required int itemId,
    required double actualPrice,
    required int quantity,
    String? storeName,
    String? note,
  });
  Future<void> addReceipt({required int purchaseId, required String imagePath});
  Future<List<Purchase>> getAllPurchases();
  Future<List<Receipt>> getReceiptsByPurchaseId(int purchaseId);
}
