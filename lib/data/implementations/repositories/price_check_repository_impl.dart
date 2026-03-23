import '../../../domain/entities/price_check.dart';
import '../../dtos/home/price_check_dto.dart';
import '../../interfaces/api/price_check_api.dart';
import '../../interfaces/repositories/price_check_repository.dart';

class PriceCheckRepositoryImpl implements PriceCheckRepository {
  final PriceCheckApi _api;

  PriceCheckRepositoryImpl(this._api);

  PriceCheck _toEntity(PriceCheckDto dto) {
    return PriceCheck(
      id: dto.checkId ?? 0,
      itemId: dto.itemId,
      checkedPrice: dto.checkedPrice,
      checkDate: dto.checkDate,
      storeName: dto.storeName,
    );
  }

  @override
  Future<void> addPriceCheck({
    required int itemId,
    required double checkedPrice,
    String? storeName,
  }) async {
    final dto = PriceCheckDto(
      itemId: itemId,
      checkedPrice: checkedPrice,
      checkDate: DateTime.now().toIso8601String(),
      storeName: storeName,
    );
    await _api.insertPriceCheck(dto);
  }

  @override
  Future<PriceCheck?> getLatestPriceCheck(int itemId) async {
    final dto = await _api.getLatestPriceCheck(itemId);
    if (dto != null) return _toEntity(dto);
    return null;
  }

  @override
  Future<List<PriceCheck>> getPriceChecksByItemId(int itemId) async {
    final dtos = await _api.getPriceChecksByItemId(itemId);
    return dtos.map((d) => _toEntity(d)).toList();
  }
}
