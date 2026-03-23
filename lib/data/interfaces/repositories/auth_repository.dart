import '../../../domain/entities/user.dart';

abstract class AuthRepository {
  Future<User?> login(String username, String password);
  Future<void> register(String username, String password);
  Future<bool> isLoggedIn();
  Future<String?> getCurrentUserId();
  Future<String?> getCurrentUsername();
  Future<void> logout();
}
