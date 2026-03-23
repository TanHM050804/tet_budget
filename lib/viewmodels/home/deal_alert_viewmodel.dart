import 'package:flutter/material.dart';
import '../../data/interfaces/repositories/shopping_item_repository.dart';
import '../../data/interfaces/repositories/price_check_repository.dart';
import '../../data/interfaces/repositories/purchase_repository.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/entities/price_check.dart';
import '../../domain/entities/category.dart';
import '../../data/interfaces/repositories/category_repository.dart';

class DealAlertItem {
  final ShoppingItem item;
  final PriceCheck? latestCheck;
  final Category category;

  DealAlertItem({required this.item, this.latestCheck, required this.category});

  double get priceDifference {
    if (latestCheck == null) return 0;
    return latestCheck!.checkedPrice - item.targetPrice;
  }

  double get percentageDifference {
    if (latestCheck == null || item.targetPrice == 0) return 0;
    return (priceDifference / item.targetPrice) * 100;
  }

  String get statusLabel {
    if (latestCheck == null) return 'Chưa kiểm tra';
    if (latestCheck!.checkedPrice < item.targetPrice) return 'Good Deal';
    if (latestCheck!.checkedPrice == item.targetPrice) return 'Normal';
    return 'Vượt ngân sách';
  }

  Color get statusColor {
    if (latestCheck == null) return Colors.grey;
    if (latestCheck!.checkedPrice < item.targetPrice) return Colors.green;
    if (latestCheck!.checkedPrice == item.targetPrice) return Colors.amber;
    return Colors.red;
  }

  bool get isGoodDeal => latestCheck != null && latestCheck!.checkedPrice < item.targetPrice;
}

class DealAlertViewModel extends ChangeNotifier {
  final ShoppingItemRepository _itemRepo;
  final PriceCheckRepository _priceCheckRepo;
  final PurchaseRepository _purchaseRepo;
  final CategoryRepository _categoryRepo;
  int userId;

  DealAlertViewModel({
    required this.userId,
    required ShoppingItemRepository itemRepository,
    required PriceCheckRepository priceCheckRepository,
    required PurchaseRepository purchaseRepository,
    required CategoryRepository categoryRepository,
  })  : _itemRepo = itemRepository,
        _priceCheckRepo = priceCheckRepository,
        _purchaseRepo = purchaseRepository,
        _categoryRepo = categoryRepository;

  void updateUserId(int id) {
    if (userId != id) {
      userId = id;
      loadDealAlerts();
    }
  }

  List<DealAlertItem> _dealItems = [];
  List<DealAlertItem> get dealItems => _dealItems;

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  int? _selectedCategoryId;
  int? get selectedCategoryId => _selectedCategoryId;

  void selectCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  // Filtered and grouped items
  Map<Category, List<DealAlertItem>> get groupedDealItems {
    final filteredItems = _selectedCategoryId == null
        ? _dealItems
        : _dealItems.where((d) => d.category.id == _selectedCategoryId).toList();

    final map = <Category, List<DealAlertItem>>{};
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

  // Best deal: the item with the most savings (most negative difference)
  DealAlertItem? get bestDeal {
    final goodDeals = _dealItems.where((d) => d.isGoodDeal).toList();
    if (goodDeals.isEmpty) return null;
    goodDeals.sort((a, b) => a.priceDifference.compareTo(b.priceDifference));
    return goodDeals.first;
  }

  Future<void> loadDealAlerts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final categories = await _categoryRepo.getCategoriesByUserId(userId);
      _categories = categories;

      final items = await _itemRepo.getItemsByUserId(userId);
      // Only show items that are NOT purchased
      final activeItems = items.where((i) => i.status != 'purchased').toList();
      final dealItems = <DealAlertItem>[];
      for (final item in activeItems) {
        final latestCheck = await _priceCheckRepo.getLatestPriceCheck(item.id);
        final category = categories.firstWhere(
          (c) => c.id == item.categoryId,
          orElse: () => Category(id: 0, userId: userId, name: 'Khác', icon: '0xe3be', budget: 0),
        );
        dealItems.add(DealAlertItem(item: item, latestCheck: latestCheck, category: category));
      }
      _dealItems = dealItems;
    } catch (e) {
      // Handle silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPriceCheck({
    required int itemId,
    required double checkedPrice,
    String? storeName,
  }) async {
    try {
      await _priceCheckRepo.addPriceCheck(
        itemId: itemId,
        checkedPrice: checkedPrice,
        storeName: storeName,
      );
      final index = _dealItems.indexWhere((d) => d.item.id == itemId);
      if (index != -1) {
        final latestCheck = await _priceCheckRepo.getLatestPriceCheck(itemId);
        _dealItems[index] = DealAlertItem(
          item: _dealItems[index].item,
          latestCheck: latestCheck,
          category: _dealItems[index].category,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> markAsPurchased({
    required int itemId,
    required double actualPrice,
    required int quantity,
    String? storeName,
    String? note,
    String? receiptImagePath,
  }) async {
    try {
      final purchaseId = await _purchaseRepo.addPurchase(
        itemId: itemId,
        actualPrice: actualPrice,
        quantity: quantity,
        storeName: storeName,
        note: note,
      );
      if (receiptImagePath != null) {
        await _purchaseRepo.addReceipt(
          purchaseId: purchaseId,
          imagePath: receiptImagePath,
        );
      }
      // Mark item as purchased
      await _itemRepo.updateItemStatus(itemId, 'purchased');
      // Remove from deal list
      _dealItems.removeWhere((d) => d.item.id == itemId);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
