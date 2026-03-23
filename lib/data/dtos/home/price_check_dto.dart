class PriceCheckDto {
  final int? checkId;
  final int itemId;
  final double checkedPrice;
  final String checkDate;
  final String? storeName;

  const PriceCheckDto({
    this.checkId,
    required this.itemId,
    required this.checkedPrice,
    required this.checkDate,
    this.storeName,
  });

  factory PriceCheckDto.fromMap(Map<String, dynamic> map) {
    return PriceCheckDto(
      checkId: map['check_id'] != null ? int.tryParse(map['check_id'].toString()) : null,
      itemId: int.tryParse(map['item_id'].toString()) ?? 0,
      checkedPrice: (map['checked_price'] as num?)?.toDouble() ?? 0.0,
      checkDate: map['check_date'] as String? ?? DateTime.now().toIso8601String(),
      storeName: map['store_name'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (checkId != null) 'check_id': checkId,
      'item_id': itemId,
      'checked_price': checkedPrice,
      'check_date': checkDate,
      'store_name': storeName,
    };
  }
}
