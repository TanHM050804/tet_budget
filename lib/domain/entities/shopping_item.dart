class ShoppingItem {
  final int id;
  final int userId;
  final int categoryId;
  final String itemName;
  final double targetPrice;
  final int quantity;
  final String? note;
  final String status;
  final String createdAt;

  const ShoppingItem({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.itemName,
    required this.targetPrice,
    required this.quantity,
    this.note,
    required this.status,
    required this.createdAt,
  });
}