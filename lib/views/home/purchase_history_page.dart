import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/home/purchase_history_viewmodel.dart';
import '../../data/interfaces/repositories/purchase_repository.dart';
import '../../data/interfaces/repositories/shopping_item_repository.dart';
import '../../data/interfaces/repositories/category_repository.dart';
import '../../utils/category_icon_utils.dart';
import '../../viewmodels/home/home_viewmodel.dart';

class PurchaseHistoryPage extends StatelessWidget {
  final int userId;
  const PurchaseHistoryPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PurchaseHistoryViewModel(
        userId: userId,
        purchaseRepository: context.read<PurchaseRepository>(),
        itemRepository: context.read<ShoppingItemRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
      ),
      child: const _PurchaseHistoryBody(),
    );
  }
}

class _PurchaseHistoryBody extends StatefulWidget {
  const _PurchaseHistoryBody();

  @override
  State<_PurchaseHistoryBody> createState() => _PurchaseHistoryBodyState();
}

class _PurchaseHistoryBodyState extends State<_PurchaseHistoryBody> {
  int _lastIndex = -1;
  int _dataVersion = -1;

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();
    final currentIndex = homeViewModel.selectedNavIndex;
    final currentDataVersion = homeViewModel.dataVersion;
    final currentUserId = homeViewModel.currentUserId ?? 0;

    if ((currentIndex == 2 && _lastIndex != 2) || currentDataVersion != _dataVersion) {
      Future.microtask(() {
        if (mounted) {
          final vm = context.read<PurchaseHistoryViewModel>();
          if (vm.userId != currentUserId) {
            vm.updateUserId(currentUserId);
          } else {
            vm.loadHistory();
          }
        }
      });
    }
    _lastIndex = currentIndex;
    _dataVersion = currentDataVersion;

    final viewModel = context.watch<PurchaseHistoryViewModel>();
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF5232),
        foregroundColor: Colors.white,
        title: const Text('Lịch sử mua sắm', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5232)))
          : viewModel.historyItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'Chưa có lịch sử mua sắm.\nHãy mua sản phẩm từ Deal Alert!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Filters row
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  ChoiceChip(
                                    label: const Text('Tất cả'),
                                    selected: viewModel.selectedCategoryId == null,
                                    onSelected: (selected) {
                                      if (selected) viewModel.selectCategory(null);
                                    },
                                    selectedColor: const Color(0xFFFF5232).withValues(alpha: 0.2),
                                    labelStyle: TextStyle(color: viewModel.selectedCategoryId == null ? const Color(0xFFFF5232) : Colors.black87, fontWeight: viewModel.selectedCategoryId == null ? FontWeight.bold : FontWeight.normal),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: viewModel.selectedCategoryId == null ? const Color(0xFFFF5232) : Colors.grey[300]!)),
                                  ),
                                  const SizedBox(width: 8),
                                  ...viewModel.categories.map((category) {
                                    final isSelected = viewModel.selectedCategoryId == category.id;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        label: Text(category.name),
                                        selected: isSelected,
                                        onSelected: (selected) {
                                          if (selected) viewModel.selectCategory(category.id);
                                        },
                                        selectedColor: const Color(0xFFFF5232).withValues(alpha: 0.2),
                                        labelStyle: TextStyle(color: isSelected ? const Color(0xFFFF5232) : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? const Color(0xFFFF5232) : Colors.grey[300]!)),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                          // Date picker action
                          IconButton(
                            icon: Icon(Icons.calendar_month, color: viewModel.selectedDate != null ? const Color(0xFFFF5232) : Colors.grey[600]),
                            onPressed: () async {
                              if (viewModel.selectedDate != null) {
                                // Double tap clears the date
                                viewModel.selectDate(null);
                                return;
                              }
                              final now = DateTime.now();
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: now,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: const ColorScheme.light(primary: Color(0xFFFF5232)),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (pickedDate != null) {
                                viewModel.selectDate(pickedDate);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    if (viewModel.selectedDate != null)
                      Container(
                        width: double.infinity,
                        color: const Color(0xFFFF5232).withValues(alpha: 0.1),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.filter_alt, size: 16, color: Color(0xFFFF5232)),
                            const SizedBox(width: 8),
                            Text(
                              'Đang lọc theo ngày: ${DateFormat('dd/MM/yyyy').format(viewModel.selectedDate!)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF5232)),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => viewModel.selectDate(null),
                              child: const Icon(Icons.close, size: 18, color: Color(0xFFFF5232)),
                            ),
                          ],
                        ),
                      ),
                    // Grouped Items
                    Expanded(
                      child: viewModel.groupedHistoryItems.isEmpty
                          ? Center(child: Text('Không có giao dịch nào thỏa mãn bộ lọc', style: TextStyle(color: Colors.grey[500])))
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: viewModel.groupedHistoryItems.length,
                              itemBuilder: (context, index) {
                                final category = viewModel.groupedHistoryItems.keys.elementAt(index);
                                final items = viewModel.groupedHistoryItems[category]!;
                                
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Category Header
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: CategoryIconUtils.getIconColor(category.icon).withValues(alpha: 0.15),
                                              shape: BoxShape.circle,
                                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))],
                                            ),
                                            child: Icon(
                                              CategoryIconUtils.getIconData(category.icon),
                                              color: CategoryIconUtils.getIconColor(category.icon),
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            category.name,
                                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text('${items.length}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      // Category Items
                                      ...items.map((historyItem) {
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 12),
                                          child: GestureDetector(
                                            onTap: () => _showPurchaseDetailDialog(context, historyItem, currencyFormat),
                                            child: _buildHistoryCard(context, historyItem, currencyFormat),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, PurchaseHistoryItem historyItem, NumberFormat format) {
    final purchase = historyItem.purchase;
    final item = historyItem.item;
    final hasReceipts = historyItem.receipts.isNotEmpty;

    String formattedDate;
    try {
      final date = DateTime.parse(purchase.purchaseDate);
      formattedDate = DateFormat('dd/MM/yyyy - HH:mm').format(date);
    } catch (_) {
      formattedDate = purchase.purchaseDate;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5232).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shopping_bag, color: Color(0xFFFF5232), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item?.itemName ?? 'Sản phẩm #${purchase.itemId}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),
              Text(
                format.format(purchase.actualPrice * purchase.quantity),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFF5232)),
              ),
            ],
          ),
          const Divider(height: 24),
          // Details
          Row(
            children: [
              _DetailChip(icon: Icons.attach_money, label: 'Đơn giá', value: format.format(purchase.actualPrice)),
              const SizedBox(width: 12),
              _DetailChip(
                icon: Icons.store,
                label: 'Cửa hàng',
                value: (purchase.storeName != null && purchase.storeName!.isNotEmpty) ? purchase.storeName! : '---',
              ),
            ],
          ),
          if (purchase.storeName != null && purchase.storeName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.store, size: 16, color: Colors.grey[500]),
              const SizedBox(width: 6),
              Text(purchase.storeName!, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            ]),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (hasReceipts) const Icon(Icons.receipt_long, size: 14, color: Colors.green),
              if (hasReceipts) const SizedBox(width: 4),
              Icon(Icons.touch_app, size: 14, color: Colors.grey[400]),
              const SizedBox(width: 4),
              Text('Nhấn để xem chi tiết', style: TextStyle(fontSize: 11, color: Colors.grey[400])),
            ],
          ),
        ],
      ),
    );
  }

  void _showPurchaseDetailDialog(BuildContext context, PurchaseHistoryItem historyItem, NumberFormat format) {
    final purchase = historyItem.purchase;
    final item = historyItem.item;
    final hasReceipts = historyItem.receipts.isNotEmpty;

    String formattedDate;
    try {
      final date = DateTime.parse(purchase.purchaseDate);
      formattedDate = DateFormat('dd/MM/yyyy - HH:mm').format(date);
    } catch (_) {
      formattedDate = purchase.purchaseDate;
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Chi tiết đơn hàng', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  GestureDetector(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close, color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 24),
              Text(item?.itemName ?? 'Sản phẩm #${purchase.itemId}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(formattedDate, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
              const Divider(height: 32),
              _buildDetailRow('Đơn giá:', format.format(purchase.actualPrice)),
              const SizedBox(height: 12),
              _buildDetailRow('Số lượng:', '${purchase.quantity}'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFF5232).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: _buildDetailRow('Tổng tiền:', format.format(purchase.actualPrice * purchase.quantity), isHighlight: true),
              ),
              if (purchase.storeName != null && purchase.storeName!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildDetailRow('Cửa hàng:', purchase.storeName!),
              ],
              if (purchase.note != null && purchase.note!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildDetailRow('Ghi chú:', purchase.note!),
              ],
              if (hasReceipts) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showReceiptDialog(context, historyItem);
                    },
                    icon: const Icon(Icons.receipt_long, color: Colors.white),
                    label: const Text('Xem hóa đơn', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF5232),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 80, child: Text(label, style: TextStyle(fontSize: 14, color: isHighlight ? const Color(0xFFFF5232) : Colors.grey[600]))),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500, color: isHighlight ? const Color(0xFFFF5232) : Colors.black87),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  void _showReceiptDialog(BuildContext context, PurchaseHistoryItem historyItem) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Hóa đơn', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...historyItem.receipts.map((receipt) {
                final file = File(receipt.imagePath);
                if (file.existsSync()) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(file, height: 300, fit: BoxFit.contain),
                  );
                }
                return Text('Không tìm thấy ảnh: ${receipt.imagePath}', style: TextStyle(color: Colors.grey[500]));
              }),
              const SizedBox(height: 16),
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng', style: TextStyle(color: Color(0xFFFF5232)))),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailChip({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: const Color(0xFFFF5232)),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
