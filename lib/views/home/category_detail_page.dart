import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/home/category_detail_viewmodel.dart';
import '../../data/interfaces/repositories/shopping_item_repository.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/shopping_item.dart';
import '../../data/interfaces/repositories/category_repository.dart';
import 'item_detail_page.dart';
import '../../utils/top_snackbar.dart';
import '../../viewmodels/home/home_viewmodel.dart';
import '../../utils/currency_input_formatter.dart';
import 'package:flutter/services.dart';

class CategoryDetailPage extends StatelessWidget {
  final Category category;
  final int userId;

  const CategoryDetailPage({
    super.key,
    required this.category,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CategoryDetailViewModel(
        category: category,
        userId: userId,
        itemRepository: context.read<ShoppingItemRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
      ),
      child: _CategoryDetailBody(category: category),
    );
  }
}

class _CategoryDetailBody extends StatelessWidget {
  final Category category;

  const _CategoryDetailBody({required this.category});

  static IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant': return Icons.restaurant;
      case 'today': return Icons.today;
      case 'directions_bus': return Icons.directions_bus;
      case 'tv': return Icons.tv;
      case 'home': return Icons.home_outlined;
      case 'card_giftcard': return Icons.card_giftcard;
      case 'phone_android': return Icons.phone_android;
      case 'checkroom': return Icons.checkroom;
      case 'movie': return Icons.movie;
      case 'brush': return Icons.brush;
      case 'medical_services': return Icons.medical_services;
      case 'school': return Icons.school;
      case 'child_care': return Icons.child_care;
      case 'pets': return Icons.pets;
      case 'flight': return Icons.flight;
      case 'shopping_cart': return Icons.shopping_cart;
      case 'star': return Icons.star;
      case 'favorite': return Icons.favorite;
      case 'work': return Icons.work;
      case 'local_cafe': return Icons.local_cafe;
      case 'fastfood': return Icons.fastfood;
      case 'train': return Icons.train;
      case 'sports_esports': return Icons.sports_esports;
      case 'fitness_center': return Icons.fitness_center;
      case 'laptop_mac': return Icons.laptop_mac;
      case 'menu_book': return Icons.menu_book;
      case 'music_note': return Icons.music_note;
      default: return Icons.category;
    }
  }

  void _showAddItemSheet(BuildContext context, CategoryDetailViewModel viewModel) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final quantityController = TextEditingController(text: '1');
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Thêm mặt hàng',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Tên mặt hàng *',
                      prefixIcon: const Icon(Icons.shopping_bag_outlined, color: Color(0xFFFF5232)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [CurrencyInputFormatter()],
                          decoration: InputDecoration(
                            labelText: 'Đơn giá *',
                            suffixText: 'đ',
                            prefixIcon: const Icon(Icons.attach_money, color: Color(0xFFFF5232)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: quantityController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'SL *',
                            prefixIcon: const Icon(Icons.numbers, color: Color(0xFFFF5232)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Ghi chú (tuỳ chọn)',
                      prefixIcon: const Icon(Icons.note_outlined, color: Color(0xFFFF5232)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        final name = nameController.text.trim();
                        final priceText = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
                        final price = double.tryParse(priceText);
                        final quantity = int.tryParse(quantityController.text.trim());
                        final note = noteController.text.trim();

                        if (name.isEmpty || price == null || price <= 0 || quantity == null || quantity <= 0) {
                          showTopSnackBar(context, 'Vui lòng nhập đầy đủ thông tin hợp lệ');
                          return;
                        }

                        final success = await viewModel.addItem(
                          itemName: name,
                          targetPrice: price,
                          quantity: quantity,
                          note: note.isEmpty ? null : note,
                        );

                        if (context.mounted) {
                          if (success) {
                            context.read<HomeViewModel>().notifyDataChanged();
                            Navigator.pop(context);
                            showTopSnackBar(context, 'Thêm mặt hàng thành công!', backgroundColor: Colors.green);
                          } else {
                            showTopSnackBar(context, 'Có lỗi xảy ra', backgroundColor: Colors.red);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF5232),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Lưu',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                    const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditBudgetDialog(BuildContext context, CategoryDetailViewModel viewModel) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0);
    final initialBudget = currencyFormat.format(viewModel.category.budget).trim();
    final controller = TextEditingController(text: initialBudget);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chỉnh sửa ngân sách'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [CurrencyInputFormatter()],
          decoration: InputDecoration(
            labelText: 'Ngân sách mới',
            suffixText: 'đ',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              final budgetText = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
              final newBudget = double.tryParse(budgetText);
              if (newBudget != null && newBudget >= 0) {
                final success = await viewModel.updateBudget(newBudget);
                if (context.mounted) {
                  Navigator.pop(ctx);
                  if (success) {
                    showTopSnackBar(context, 'Cập nhật ngân sách thành công!', backgroundColor: Colors.green);
                  } else {
                    showTopSnackBar(context, 'Có lỗi xảy ra', backgroundColor: Colors.red);
                  }
                }
              } else {
                showTopSnackBar(context, 'Vui lòng nhập số tiền hợp lệ');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF5232)),
            child: const Text('Lưu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CategoryDetailViewModel>();
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF5232),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Icon(_getIconData(category.icon), color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                category.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Summary card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF5232), Color(0xFFFF7961)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF5232).withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Ngân sách', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    GestureDetector(
                      onTap: () => _showEditBudgetDialog(context, viewModel),
                      child: const Icon(Icons.edit, color: Colors.white, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  currencyFormat.format(viewModel.category.budget),
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Đã chi', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormat.format(viewModel.totalSpending),
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Còn lại', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormat.format(viewModel.category.budget - viewModel.totalSpending),
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: viewModel.category.budget > 0
                        ? (viewModel.totalSpending / viewModel.category.budget).clamp(0.0, 1.0)
                        : 0,
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      viewModel.totalSpending > viewModel.category.budget
                          ? Colors.red[300]!
                          : viewModel.totalSpending == viewModel.category.budget && viewModel.totalSpending > 0
                              ? Colors.amber[300]!
                              : Colors.greenAccent,
                    ),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),

          // Section title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  'Danh sách mặt hàng',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const Spacer(),
                Text(
                  '${viewModel.items.length} items',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Item list
          Expanded(
            child: viewModel.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_basket_outlined, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          viewModel.isLoading ? 'Đang tải...' : 'Chưa có mặt hàng nào.\nNhấn + để thêm!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[500], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: viewModel.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = viewModel.items[index];
                      return _buildItemTile(context, item, viewModel, currencyFormat);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemSheet(context, viewModel),
        backgroundColor: const Color(0xFFFF5232),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildItemTile(
    BuildContext context,
    ShoppingItem item,
    CategoryDetailViewModel viewModel,
    NumberFormat format,
  ) {
    final totalCost = item.targetPrice * item.quantity;
    String formattedDate;
    try {
      final date = DateTime.parse(item.createdAt);
      formattedDate = DateFormat('EEE dd.MM.yyyy').format(date);
    } catch (_) {
      formattedDate = item.createdAt;
    }

    return Dismissible(
      key: Key('item_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Xóa mặt hàng?'),
            content: Text('Bạn muốn xóa "${item.itemName}"?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Xóa', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) async {
        final success = await viewModel.deleteItem(item.id);
        if (success && context.mounted) {
          context.read<HomeViewModel>().notifyDataChanged();
        }
      },
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ItemDetailPage(item: item)),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Leading icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5232).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFFFF5232), size: 22),
              ),
              const SizedBox(width: 14),
              // Name and date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              // Total cost
              Text(
                format.format(totalCost),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFF5232)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
