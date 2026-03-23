import 'package:flutter/material.dart';
import '../../data/interfaces/repositories/auth_repository.dart';

class RegisterViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  RegisterViewModel(this._authRepository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  Future<bool> register(String username, String password) async {
    _setLoading(true);
    _clearError();
    _successMessage = null;

    // Validation
    if (username.trim().isEmpty) {
      _setError('Username không được để trống');
      _setLoading(false);
      return false;
    }

    if (password.length < 6) {
      _setError('Password phải ít nhất 6 ký tự');
      _setLoading(false);
      return false;
    }

    try {
      await _authRepository.register(username, password);
      _successMessage = 'Đăng ký thành công';
      notifyListeners();
      return true;
    } catch (e) {
      // The repository throws an Exception with message 'Username đã tồn tại' if duplicate
      if (e.toString().contains('Username đã tồn tại')) {
        _setError('Username đã tồn tại');
      } else {
        _setError('Lỗi đăng ký: ${e.toString()}');
      }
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
