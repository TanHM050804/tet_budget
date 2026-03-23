class PurchaseDto {
  final int? purchaseId;
  final int itemId;
  final double actualPrice;
  final int quantity;
  final String purchaseDate;
  final String? storeName;
  final String? note;

  const PurchaseDto({
    this.purchaseId,
    required this.itemId,
    required this.actualPrice,
    required this.quantity,
    required this.purchaseDate,
    this.storeName,
    this.note,
  });

  factory PurchaseDto.fromMap(Map<String, dynamic> map) {
    return PurchaseDto(
      purchaseId: map['purchase_id'] != null ? int.tryParse(map['purchase_id'].toString()) : null,
      itemId: int.tryParse(map['item_id'].toString()) ?? 0,
      actualPrice: (map['actual_price'] as num?)?.toDouble() ?? 0.0,
      quantity: int.tryParse(map['quantity'].toString()) ?? 0,
      purchaseDate: map['purchase_date'] as String? ?? DateTime.now().toIso8601String(),
      storeName: map['store_name'] as String?,
      note: map['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (purchaseId != null) 'purchase_id': purchaseId,
      'item_id': itemId,
      'actual_price': actualPrice,
      'quantity': quantity,
      'purchase_date': purchaseDate,
      'store_name': storeName,
      'note': note,
    };
  }
}
