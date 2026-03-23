import '../../../domain/entities/user.dart';
import '../../interfaces/api/auth_api.dart';
import '../../interfaces/mapper/auth_mapper.dart';
import '../../interfaces/repositories/auth_repository.dart';
import '../local/password_hasher.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi _authApi;
  final AuthMapper _authMapper;

  AuthRepositoryImpl(this._authApi, this._authMapper);

  @override
  Future<User?> login(String username, String password) async {
    final hashedPassword = PasswordHasher.sha256Hash(password);
    final userDto =
        await _authApi.findUserByUsernameAndPassword(username, hashedPassword);

    if (userDto == null) return null;

    final user = _authMapper.toUser(userDto);

    // Save session
    await _authApi.deleteAllSessions();
    final sessionDto = _authMapper.toSessionDto(user.id);
    await _authApi.insertSession(sessionDto);

    return user;
  }

  @override
  Future<void> register(String username, String password) async {
    // Check if username exists
    final existing = await _authApi.findUserByUsername(username);
    if (existing != null) {
      throw Exception('Username đã tồn tại');
    }

    // Insert new user
    final hashedPassword = PasswordHasher.sha256Hash(password);
    final userDto = _authMapper.toUserDto(username, hashedPassword);
    await _authApi.insertUser(userDto);
  }

  @override
  Future<bool> isLoggedIn() async {
    final session = await _authApi.getActiveSession();
    return session != null;
  }

  @override
  Future<String?> getCurrentUserId() async {
    final session = await _authApi.getActiveSession();
    if (session != null) {
      return session.userId.toString();
    }
    return null;
  }

  @override
  Future<String?> getCurrentUsername() async {
    final session = await _authApi.getActiveSession();
    if (session != null) {
      final userDto = await _authApi.findUserById(session.userId);
      return userDto?.username;
    }
    return null;
  }

  @override
  Future<void> logout() async {
    await _authApi.deleteAllSessions();
  }
}
