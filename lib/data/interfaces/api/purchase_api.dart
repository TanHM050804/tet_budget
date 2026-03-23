import '../../dtos/home/purchase_dto.dart';

abstract class PurchaseApi {
  Future<int> insertPurchase(PurchaseDto dto);
  Future<List<PurchaseDto>> getAllPurchases();
  Future<List<PurchaseDto>> getPurchasesByItemId(int itemId);
}
