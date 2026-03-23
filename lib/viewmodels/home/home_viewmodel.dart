import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/implementations/local/app_database.dart';
import '../../data/interfaces/repositories/auth_repository.dart';
import '../../data/interfaces/repositories/category_repository.dart';
import '../../data/interfaces/repositories/category_type_repository.dart';
import '../../data/interfaces/repositories/purchase_repository.dart';
import '../../data/interfaces/repositories/shopping_item_repository.dart';
import '../../domain/entities/category.dart';

class HomeViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final CategoryRepository _categoryRepository;
  final CategoryTypeRepository _categoryTypeRepository;
  final PurchaseRepository _purchaseRepository;
  final ShoppingItemRepository _shoppingItemRepository;

  HomeViewModel(
      this._authRepository, this._categoryRepository, this._categoryTypeRepository,
      this._purchaseRepository, this._shoppingItemRepository) {
    _init();
  }

  String _username = "User";
  String get username => _username;

  int _dataVersion = 0;
  int get dataVersion => _dataVersion;

  void notifyDataChanged() {
    _dataVersion++;
    debugPrint('[HOME VIEWMODEL] Data version incremented to $_dataVersion');
    notifyListeners();
  }

  int? _currentUserId;
  int? get currentUserId => _currentUserId;

  // Total planned budget
  double get totalBudget {
    double total = 0;
    for (final c in _categories) {
      total += c.budget;
    }
    return total;
  }

  // Spending per category
  Map<int, double> _categorySpending = {};
  Map<int, double> get categorySpending => _categorySpending;

  double getSpendingForCategory(int categoryId) {
    return _categorySpending[categoryId] ?? 0;
  }

  // Total actual spending across all categories
  double get totalActualSpending {
    double total = 0;
    for (final v in _categorySpending.values) {
      total += v;
    }
    return total;
  }

  // Remaining = budget - actual
  double get remainingBudget => totalBudget - totalActualSpending;

  String get currentMonthYear {
    final now = DateTime.now();
    return DateFormat('MM/yyyy').format(now);
  }

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  // Predefined category options matching the reference image
  static const List<Map<String, dynamic>> predefinedCategoryOptions = [
    {'name': 'Chế độ ăn', 'icon': 'restaurant', 'isCustom': false},
    {'name': 'Hằng ngày', 'icon': 'today', 'isCustom': false},
    {'name': 'Giao thông', 'icon': 'directions_bus', 'isCustom': false},
    {'name': 'Xã hội', 'icon': 'tv', 'isCustom': false},
    {'name': 'Dân cư', 'icon': 'home', 'isCustom': false},
    {'name': 'Quà tặng', 'icon': 'card_giftcard', 'isCustom': false},
    {'name': 'Giao tiếp', 'icon': 'phone_android', 'isCustom': false},
    {'name': 'Quần áo', 'icon': 'checkroom', 'isCustom': false},
    {'name': 'Giải trí', 'icon': 'movie', 'isCustom': false},
    {'name': 'Sắc đẹp', 'icon': 'brush', 'isCustom': false},
    {'name': 'Y khoa', 'icon': 'medical_services', 'isCustom': false},
    {'name': 'Giáo dục', 'icon': 'school', 'isCustom': false},
    {'name': 'Đứa bé', 'icon': 'child_care', 'isCustom': false},
    {'name': 'Vật nuôi', 'icon': 'pets', 'isCustom': false},
    {'name': 'Du lịch', 'icon': 'flight', 'isCustom': false},
    {'name': 'Mua sắm', 'icon': 'shopping_cart', 'isCustom': false},
  ];

  List<Map<String, dynamic>> _customCategoryOptions = [];
  List<Map<String, dynamic>> get allCategoryOptions => 
      [...predefinedCategoryOptions, ..._customCategoryOptions];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _selectedNavIndex = 0;
  int get selectedNavIndex => _selectedNavIndex;

  void onNavTap(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  Future<void> reloadData() async {
    await _init();
  }

  Future<void> _init() async {
    await _loadUserId();
    await loadCategories();
    await loadCustomCategoryTypes();
    await loadCategorySpending();
  }

  Future<void> _loadUserId() async {
    final userIdStr = await _authRepository.getCurrentUserId();
    if (userIdStr != null) {
      _currentUserId = int.tryParse(userIdStr);
    }
    final name = await _authRepository.getCurrentUsername();
    if (name != null && name.isNotEmpty) {
      _username = name;
    }
    notifyListeners();
  }

  Future<void> loadCategories() async {
    if (_currentUserId == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _categoryRepository.getCategoriesByUserId(_currentUserId!);
    } catch (e) {
      // Handle error silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategorySpending() async {
    try {
      final spending = await AppDatabase.instance.getSpendingByCategory();
      debugPrint('[SPENDING] Result from DB: $spending');
      _categorySpending = spending;
      notifyDataChanged();
    } catch (e) {
      debugPrint('[SPENDING] ERROR: $e');
    }
  }

  Future<bool> addCategory(String name, String icon, double budget) async {
    if (_currentUserId == null) return false;

    try {
      await _categoryRepository.addCategory(_currentUserId!, name, icon, budget);
      await loadCategories();
      notifyDataChanged();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteCategory(int categoryId) async {
    try {
      await _categoryRepository.deleteCategory(categoryId);
      await loadCategories();
      notifyDataChanged();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> loadCustomCategoryTypes() async {
    if (_currentUserId == null) return;
    try {
      final customTypes = await _categoryTypeRepository.getCategoryTypesByUserId(_currentUserId!);
      _customCategoryOptions = customTypes.map((t) => {
        'id': int.parse(t['id']!),
        'name': t['name'],
        'icon': t['icon'],
        'isCustom': true,
      }).toList();
      notifyListeners();
    } catch (e) {
      // Handle silently
    }
  }

  Future<String?> addCustomCategoryType(String name, String icon) async {
    if (_currentUserId == null) return "User not logged in";
    try {
      final isDuplicate = await _categoryTypeRepository.isDuplicate(name, _currentUserId!);
      if (isDuplicate) return "Tên danh mục đã tồn tại";
      
      await _categoryTypeRepository.addCategoryType(_currentUserId!, name, icon);
      await loadCustomCategoryTypes();
      return null; // Return null means success
    } catch (e) {
      return "Có lỗi xảy ra: ${e.toString()}";
    }
  }

  Future<bool> deleteCustomCategoryType(int id) async {
    try {
      await _categoryTypeRepository.deleteCategoryType(id);
      await loadCustomCategoryTypes();
      return true;
    } catch (e) {
      return false;
    }
  }
}
