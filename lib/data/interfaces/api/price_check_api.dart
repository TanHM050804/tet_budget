import '../../dtos/home/price_check_dto.dart';

abstract class PriceCheckApi {
  Future<void> insertPriceCheck(PriceCheckDto dto);
  Future<PriceCheckDto?> getLatestPriceCheck(int itemId);
  Future<List<PriceCheckDto>> getPriceChecksByItemId(int itemId);
}
