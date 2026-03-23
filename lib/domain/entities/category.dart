class Category {
  final int id;
  final int userId;
  final String name;
  final String icon;
  final double budget;

  const Category({
    required this.id,
    required this.userId,
    required this.name,
    required this.icon,
    required this.budget,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id && other.userId == userId;
  }

  @override
  int get hashCode => id.hashCode ^ userId.hashCode;
}