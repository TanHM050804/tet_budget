import 'package:flutter/material.dart';
import '../../data/interfaces/repositories/shopping_item_repository.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/entities/category.dart';

import '../../data/interfaces/repositories/category_repository.dart';

class CategoryDetailViewModel extends ChangeNotifier {
  final ShoppingItemRepository _itemRepository;
  final CategoryRepository _categoryRepository;
  Category _category;
  final int userId;

  CategoryDetailViewModel({
    required Category category,
    required this.userId,
    required ShoppingItemRepository itemRepository,
    required CategoryRepository categoryRepository,
  })  : _category = category,
        _itemRepository = itemRepository,
        _categoryRepository = categoryRepository {
    loadItems();
  }

  Category get category => _category;

  List<ShoppingItem> _items = [];
  List<ShoppingItem> get items => _items;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  double get totalSpending {
    double total = 0;
    for (final item in _items) {
      total += item.targetPrice * item.quantity;
    }
    return total;
  }

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _itemRepository.getItemsByCategoryId(category.id);
    } catch (e) {
      // Handle silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addItem({
    required String itemName,
    required double targetPrice,
    required int quantity,
    String? note,
  }) async {
    try {
      await _itemRepository.addItem(
        userId: userId,
        categoryId: category.id,
        itemName: itemName,
        targetPrice: targetPrice,
        quantity: quantity,
        note: note,
      );
      await loadItems();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteItem(int itemId) async {
    try {
      await _itemRepository.deleteItem(itemId);
      await loadItems();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateBudget(double newBudget) async {
    try {
      await _categoryRepository.updateCategoryBudget(_category.id, newBudget);
      _category = Category(
        id: _category.id,
        userId: _category.userId,
        name: _category.name,
        icon: _category.icon,
        budget: newBudget,
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
