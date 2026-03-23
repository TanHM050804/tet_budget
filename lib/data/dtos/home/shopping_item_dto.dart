class ShoppingItemDto {
  final int? itemId;
  final int userId;
  final int categoryId;
  final String itemName;
  final double targetPrice;
  final int quantity;
  final String? note;
  final String status;
  final String createdAt;

  const ShoppingItemDto({
    this.itemId,
    required this.userId,
    required this.categoryId,
    required this.itemName,
    required this.targetPrice,
    required this.quantity,
    this.note,
    this.status = 'active',
    required this.createdAt,
  });

  factory ShoppingItemDto.fromMap(Map<String, dynamic> map) {
    return ShoppingItemDto(
      itemId: map['item_id'] != null ? int.tryParse(map['item_id'].toString()) : null,
      userId: int.tryParse(map['user_id'].toString()) ?? 0,
      categoryId: int.tryParse(map['category_id'].toString()) ?? 0,
      itemName: map['item_name'] as String? ?? '',
      targetPrice: (map['target_price'] as num?)?.toDouble() ?? 0.0,
      quantity: int.tryParse(map['quantity'].toString()) ?? 0,
      note: map['note'] as String?,
      status: map['status'] as String? ?? 'active',
      createdAt: map['created_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (itemId != null) 'item_id': itemId,
      'user_id': userId,
      'category_id': categoryId,
      'item_name': itemName,
      'target_price': targetPrice,
      'quantity': quantity,
      'note': note,
      'status': status,
      'created_at': createdAt,
    };
  }
}
