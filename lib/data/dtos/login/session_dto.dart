class SessionDto {
  final int? id;
  final int userId;

  const SessionDto({
    this.id,
    required this.userId,
  });

  factory SessionDto.fromMap(Map<String, dynamic> map) {
    return SessionDto(
      id: map['id'] != null ? int.tryParse(map['id'].toString()) : null,
      userId: int.tryParse(map['userId'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
    };
  }
}
