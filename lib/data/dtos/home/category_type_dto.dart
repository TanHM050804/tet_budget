class CategoryTypeDto {
  final int? id;
  final int userId;
  final String name;
  final String icon;

  const CategoryTypeDto({
    this.id,
    required this.userId,
    required this.name,
    required this.icon,
  });

  factory CategoryTypeDto.fromMap(Map<String, dynamic> map) {
    return CategoryTypeDto(
      id: map['id'] != null ? int.tryParse(map['id'].toString()) : null,
      userId: int.tryParse(map['user_id'].toString()) ?? 0,
      name: map['name'] as String? ?? '',
      icon: map['icon'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'name': name,
      'icon': icon,
    };
  }
}
