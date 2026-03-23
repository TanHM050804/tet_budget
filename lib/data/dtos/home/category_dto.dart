class CategoryDto {
  final int? categoryId;
  final int userId;
  final String name;
  final String icon;
  final double budget;
  final String? createdAt;

  const CategoryDto({
    this.categoryId,
    required this.userId,
    required this.name,
    required this.icon,
    required this.budget,
    this.createdAt,
  });

  factory CategoryDto.fromMap(Map<String, dynamic> map) {
    return CategoryDto(
      categoryId: map['category_id'] != null
          ? int.tryParse(map['category_id'].toString())
          : null,
      userId: int.tryParse(map['user_id'].toString()) ?? 0,
      name: map['name'] as String? ?? '',
      icon: map['icon'] as String? ?? '',
      budget: (map['budget'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (categoryId != null) 'category_id': categoryId,
      'user_id': userId,
      'name': name,
      'icon': icon,
      'budget': budget,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
  }
}
