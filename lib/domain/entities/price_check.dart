class PriceCheck {
  final int id;
  final int itemId;
  final double checkedPrice;
  final String checkDate;
  final String? storeName;

  const PriceCheck({
    required this.id,
    required this.itemId,
    required this.checkedPrice,
    required this.checkDate,
    this.storeName,
  });
}