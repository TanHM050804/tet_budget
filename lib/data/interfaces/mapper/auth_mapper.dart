import '../../../domain/entities/user.dart';
import '../../../domain/entities/session.dart';
import '../../dtos/login/user_dto.dart';
import '../../dtos/login/session_dto.dart';

abstract class AuthMapper {
  User toUser(UserDto dto);
  UserDto toUserDto(String username, String hashedPassword);
  Session toSession(SessionDto dto);
  SessionDto toSessionDto(int userId);
}
