class Purchase {
  final int id;
  final int itemId;
  final double actualPrice;
  final int quantity;
  final String purchaseDate;
  final String? storeName;
  final String? note;

  const Purchase({
    required this.id,
    required this.itemId,
    required this.actualPrice,
    required this.quantity,
    required this.purchaseDate,
    this.storeName,
    this.note,
  });
}