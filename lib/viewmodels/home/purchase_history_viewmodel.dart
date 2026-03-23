import 'package:flutter/material.dart';
import '../../data/interfaces/repositories/purchase_repository.dart';
import '../../data/interfaces/repositories/shopping_item_repository.dart';
import '../../domain/entities/purchase.dart';
import '../../domain/entities/receipt.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/entities/category.dart';
import '../../data/interfaces/repositories/category_repository.dart';

class PurchaseHistoryItem {
  final Purchase purchase;
  final ShoppingItem? item;
  final Category category;
  final List<Receipt> receipts;

  PurchaseHistoryItem({
    required this.purchase,
    required this.category,
    this.item,
    this.receipts = const [],
  });
}

class PurchaseHistoryViewModel extends ChangeNotifier {
  final PurchaseRepository _purchaseRepo;
  final ShoppingItemRepository _itemRepo;
  final CategoryRepository _categoryRepo;
  int userId;

  PurchaseHistoryViewModel({
    required this.userId,
    required PurchaseRepository purchaseRepository,
    required ShoppingItemRepository itemRepository,
    required CategoryRepository categoryRepository,
  })  : _purchaseRepo = purchaseRepository,
        _itemRepo = itemRepository,
        _categoryRepo = categoryRepository;

  void updateUserId(int id) {
    if (userId != id) {
      userId = id;
      loadHistory();
    }
  }

  List<PurchaseHistoryItem> _historyItems = [];
  List<PurchaseHistoryItem> get historyItems => _historyItems;

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  int? _selectedCategoryId;
  int? get selectedCategoryId => _selectedCategoryId;

  DateTime? _selectedDate;
  DateTime? get selectedDate => _selectedDate;

  void selectCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void selectDate(DateTime? date) {
    _selectedDate = date;
    notifyListeners();
  }

  // Filtered and grouped items
  Map<Category, List<PurchaseHistoryItem>> get groupedHistoryItems {
    var filteredItems = _historyItems;

    if (_selectedCategoryId != null) {
      filteredItems = filteredItems.where((d) => d.category.id == _selectedCategoryId).toList();
    }

    if (_selectedDate != null) {
      filteredItems = filteredItems.where((d) {
        final purchaseDate = DateTime.parse(d.purchase.purchaseDate);
        return purchaseDate.year == _selectedDate!.year &&
               purchaseDate.month == _selectedDate!.month &&
               purchaseDate.day == _selectedDate!.day;
      }).toList();
    }

    final map = <Category, List<PurchaseHistoryItem>>{};
    for (var item in filteredItems) {
      if (!map.containsKey(item.category)) {
        map[item.category] = [];
      }
      map[item.category]!.add(item);
    }
    return map;
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      final categories = await _categoryRepo.getCategoriesByUserId(userId);
      _categories = categories;

      final purchases = await _purchaseRepo.getAllPurchases();
      final items = <PurchaseHistoryItem>[];
      for (final p in purchases) {
        final item = await _itemRepo.getItemById(p.itemId);
        final receipts = await _purchaseRepo.getReceiptsByPurchaseId(p.id);
        
        Category category = Category(id: 0, userId: userId, name: 'Khác', icon: '0xe3be', budget: 0);
        if (item != null) {
          try {
            category = categories.firstWhere((c) => c.id == item.categoryId);
          } catch (_) {
            // Category not found, keep the default 'Khác' category
          }
        }

        items.add(PurchaseHistoryItem(
          purchase: p,
          item: item,
          category: category,
          receipts: receipts,
        ));
      }
      _historyItems = items;
    } catch (e) {
      // Handle silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
