class UserDto {
  final int? id;
  final String username;
  final String password;

  const UserDto({
    this.id,
    required this.username,
    required this.password,
  });

  factory UserDto.fromMap(Map<String, dynamic> map) {
    return UserDto(
      id: map['id'] != null ? int.tryParse(map['id'].toString()) : null,
      username: map['username'] as String,
      password: map['password'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'password': password,
    };
  }
}
