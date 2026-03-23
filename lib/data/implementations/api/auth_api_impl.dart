import '../../dtos/login/user_dto.dart';
import '../../dtos/login/session_dto.dart';
import '../../interfaces/api/auth_api.dart';
import '../local/app_database.dart';

class AuthApiImpl implements AuthApi {
  final AppDatabase _dbHelper;

  AuthApiImpl({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  @override
  Future<void> insertUser(UserDto userDto) async {
    final db = await _dbHelper.database;
    await db.insert('users', userDto.toMap());
  }

  @override
  Future<UserDto?> findUserByUsername(String username) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    if (maps.isNotEmpty) {
      return UserDto.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<UserDto?> findUserByUsernameAndPassword(
      String username, String hashedPassword) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, hashedPassword],
    );
    if (maps.isNotEmpty) {
      return UserDto.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<void> insertSession(SessionDto sessionDto) async {
    final db = await _dbHelper.database;
    await db.insert('sessions', sessionDto.toMap());
  }

  @override
  Future<void> deleteAllSessions() async {
    final db = await _dbHelper.database;
    await db.delete('sessions');
  }

  @override
  Future<SessionDto?> getActiveSession() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('sessions');
    if (maps.isNotEmpty) {
      return SessionDto.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<UserDto?> findUserById(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (maps.isNotEmpty) {
      return UserDto.fromMap(maps.first);
    }
    return null;
  }
}
