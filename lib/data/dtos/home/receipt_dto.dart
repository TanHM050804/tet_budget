class ReceiptDto {
  final int? receiptId;
  final int purchaseId;
  final String imagePath;

  const ReceiptDto({
    this.receiptId,
    required this.purchaseId,
    required this.imagePath,
  });

  factory ReceiptDto.fromMap(Map<String, dynamic> map) {
    return ReceiptDto(
      receiptId: map['receipt_id'] != null ? int.tryParse(map['receipt_id'].toString()) : null,
      purchaseId: int.tryParse(map['purchase_id'].toString()) ?? 0,
      imagePath: map['image_path'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (receiptId != null) 'receipt_id': receiptId,
      'purchase_id': purchaseId,
      'image_path': imagePath,
    };
  }
}
