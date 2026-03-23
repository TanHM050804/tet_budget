import '../../../domain/entities/user.dart';
import '../../../domain/entities/session.dart';
import '../../dtos/login/user_dto.dart';
import '../../dtos/login/session_dto.dart';
import '../../interfaces/mapper/auth_mapper.dart';

class AuthMapperImpl implements AuthMapper {
  @override
  User toUser(UserDto dto) {
    return User(
      id: dto.id ?? 0,
      username: dto.username,
      password: dto.password,
    );
  }

  @override
  UserDto toUserDto(String username, String hashedPassword) {
    return UserDto(
      username: username,
      password: hashedPassword,
    );
  }

  @override
  Session toSession(SessionDto dto) {
    return Session(
      id: dto.id ?? 0,
      userId: dto.userId,
    );
  }

  @override
  SessionDto toSessionDto(int userId) {
    return SessionDto(
      userId: userId,
    );
  }
}
