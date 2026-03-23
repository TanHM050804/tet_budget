import '../../dtos/login/user_dto.dart';
import '../../dtos/login/session_dto.dart';

abstract class AuthApi {
  Future<void> insertUser(UserDto userDto);
  Future<UserDto?> findUserByUsername(String username);
  Future<UserDto?> findUserByUsernameAndPassword(String username, String hashedPassword);
  Future<void> insertSession(SessionDto sessionDto);
  Future<void> deleteAllSessions();
  Future<SessionDto?> getActiveSession();
  Future<UserDto?> findUserById(int userId);
}
