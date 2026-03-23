import 'package:flutter/material.dart';
import '../../data/interfaces/repositories/auth_repository.dart';
import '../../domain/entities/user.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  LoginViewModel(this._authRepository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  User? _currentUser;
  User? get currentUser => _currentUser;

  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final user = await _authRepository.login(username, password);
      
      if (user != null) {
        _currentUser = user;
        return true;
      } else {
        _setError('Sai username hoặc password');
        return false;
      }
    } catch (e) {
      _setError('Lỗi đăng nhập: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
