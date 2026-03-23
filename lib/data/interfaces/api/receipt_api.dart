import '../../dtos/home/receipt_dto.dart';

abstract class ReceiptApi {
  Future<void> insertReceipt(ReceiptDto dto);
  Future<List<ReceiptDto>> getReceiptsByPurchaseId(int purchaseId);
}
