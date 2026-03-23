import 'package:flutter/material.dart';
import '../../data/implementations/local/app_database.dart';
import '../../data/interfaces/repositories/category_repository.dart';
import '../../domain/entities/category.dart';

class CategorySpendingItem {
  final Category category;
  final double spent;
  final double percentage;
  final Color color;

  CategorySpendingItem({
    required this.category,
    required this.spent,
    required this.percentage,
    required this.color,
  });
}

class DailySpendingItem {
  final String date;
  final double total;

  DailySpendingItem({required this.date, required this.total});
}

class AnalyticsViewModel extends ChangeNotifier {
  final CategoryRepository _categoryRepository;
  int userId;

  AnalyticsViewModel({
    required this.userId,
    required CategoryRepository categoryRepository,
  }) : _categoryRepository = categoryRepository;

  void updateUserId(int id) {
    if (userId != id) {
      userId = id;
      loadData();
    }
  }

  // Chart colors palette
  static const List<Color> _chartColors = [
    Color(0xFFFF5232),
    Color(0xFFFF7961),
    Color(0xFFFFAB91),
    Color(0xFF7E57C2),
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
    Color(0xFFFFCA28),
    Color(0xFFEC407A),
    Color(0xFF26C6DA),
    Color(0xFFFF7043),
    Color(0xFF8D6E63),
    Color(0xFF78909C),
  ];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _selectedYear = DateTime.now().year;
  int get selectedYear => _selectedYear;

  int _selectedMonth = DateTime.now().month;
  int get selectedMonth => _selectedMonth;

  List<CategorySpendingItem> _categorySpending = [];
  List<CategorySpendingItem> get categorySpending => _categorySpending;

  List<DailySpendingItem> _dailySpending = [];
  List<DailySpendingItem> get dailySpending => _dailySpending;

  double _totalSpending = 0;
  double get totalSpending => _totalSpending;

  void previousMonth() {
    if (_selectedMonth == 1) {
      _selectedMonth = 12;
      _selectedYear--;
    } else {
      _selectedMonth--;
    }
    loadData();
  }

  void nextMonth() {
    if (_selectedMonth == 12) {
      _selectedMonth = 1;
      _selectedYear++;
    } else {
      _selectedMonth++;
    }
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load categories
      final categories = await _categoryRepository.getCategoriesByUserId(userId);

      // Load spending per category for the selected month
      final spendingMap = await AppDatabase.instance
          .getSpendingByCategoryForMonth(userId, _selectedYear, _selectedMonth);

      // Load daily spending
      final dailyMap = await AppDatabase.instance
          .getDailySpendingForMonth(userId, _selectedYear, _selectedMonth);

      // Calculate total
      double total = 0;
      for (final v in spendingMap.values) {
        total += v;
      }
      _totalSpending = total;

      // Build category spending items
      _categorySpending = [];
      for (int i = 0; i < categories.length; i++) {
        final cat = categories[i];
        final spent = spendingMap[cat.id] ?? 0;
        final percentage = total > 0 ? (spent / total * 100) : 0.0;
        _categorySpending.add(CategorySpendingItem(
          category: cat,
          spent: spent,
          percentage: percentage,
          color: _chartColors[i % _chartColors.length],
        ));
      }

      // Sort by spent descending
      _categorySpending.sort((a, b) => b.spent.compareTo(a.spent));

      // Build daily spending items
      _dailySpending = dailyMap.entries
          .map((e) => DailySpendingItem(date: e.key, total: e.value))
          .toList();
    } catch (e) {
      // Handle silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
