import '../../../domain/entities/price_check.dart';

abstract class PriceCheckRepository {
  Future<void> addPriceCheck({
    required int itemId,
    required double checkedPrice,
    String? storeName,
  });
  Future<PriceCheck?> getLatestPriceCheck(int itemId);
  Future<List<PriceCheck>> getPriceChecksByItemId(int itemId);
}
