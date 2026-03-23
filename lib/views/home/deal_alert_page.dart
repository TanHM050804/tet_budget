import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../viewmodels/home/deal_alert_viewmodel.dart';
import '../../data/interfaces/repositories/shopping_item_repository.dart';
import '../../data/interfaces/repositories/price_check_repository.dart';
import '../../data/interfaces/repositories/purchase_repository.dart';
import '../../data/interfaces/repositories/category_repository.dart';
import '../../utils/top_snackbar.dart';
import '../../utils/category_icon_utils.dart';
import '../../utils/currency_input_formatter.dart';
import 'package:flutter/services.dart';
import '../../viewmodels/home/home_viewmodel.dart';

class DealAlertPage extends StatelessWidget {
  final int userId;

  const DealAlertPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DealAlertViewModel(
        userId: userId,
        itemRepository: context.read<ShoppingItemRepository>(),
        priceCheckRepository: context.read<PriceCheckRepository>(),
        purchaseRepository: context.read<PurchaseRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
      ),
      child: const _DealAlertBody(),
    );
  }
}

class _DealAlertBody extends StatefulWidget {
  const _DealAlertBody();

  @override
  State<_DealAlertBody> createState() => _DealAlertBodyState();
}

class _DealAlertBodyState extends State<_DealAlertBody> {
  int _lastIndex = -1;
  int _dataVersion = -1;

  void _showPriceCheckDialog(BuildContext context, DealAlertItem dealItem, DealAlertViewModel viewModel) {
    final defaultPrice = dealItem.latestCheck?.checkedPrice ?? dealItem.item.targetPrice;
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0);
    final initialPrice = currencyFormat.format(defaultPrice).trim();
    final priceController = TextEditingController(text: initialPrice);
    final storeController = TextEditingController(text: dealItem.latestCheck?.storeName ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('Kiểm tra giá: ${dealItem.item.itemName}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Giá mục tiêu: ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0).format(dealItem.item.targetPrice)}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                const SizedBox(height: 20),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [CurrencyInputFormatter()],
                  decoration: InputDecoration(
                    labelText: 'Giá thực tế *', suffixText: 'đ',
                    prefixIcon: const Icon(Icons.attach_money, color: Color(0xFFFF5232)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: storeController,
                  decoration: InputDecoration(
                    labelText: 'Tên cửa hàng (tuỳ chọn)',
                    prefixIcon: const Icon(Icons.store, color: Color(0xFFFF5232)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2)),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final priceText = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
                          final price = double.tryParse(priceText);
                          if (price == null || price <= 0) {
                            showTopSnackBar(context, 'Vui lòng nhập giá hợp lệ');
                            return;
                          }
                          final store = storeController.text.trim();
                          final success = await viewModel.addPriceCheck(itemId: dealItem.item.id, checkedPrice: price, storeName: store.isEmpty ? null : store);
                          if (context.mounted) {
                            Navigator.pop(context);
                            if (success) showTopSnackBar(context, 'Đã lưu giá!', backgroundColor: Colors.green);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFF5232)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Để mua sau', style: TextStyle(color: Color(0xFFFF5232), fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final priceText = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
                          final price = double.tryParse(priceText);
                          if (price == null || price <= 0) {
                            showTopSnackBar(context, 'Vui lòng nhập giá hợp lệ');
                            return;
                          }
                          final store = storeController.text.trim();
                          // Save price check first
                          await viewModel.addPriceCheck(itemId: dealItem.item.id, checkedPrice: price, storeName: store.isEmpty ? null : store);
                          if (context.mounted) {
                            Navigator.pop(context);
                            _showPurchaseForm(context, dealItem, viewModel, price, store.isEmpty ? null : store);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5232),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Đã thanh toán', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPurchaseForm(BuildContext context, DealAlertItem dealItem, DealAlertViewModel viewModel, double defaultPrice, String? defaultStore) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0);
    final initialPrice = currencyFormat.format(defaultPrice).trim();
    final priceController = TextEditingController(text: initialPrice);
    final quantityController = TextEditingController(text: dealItem.item.quantity.toString());
    final storeController = TextEditingController(text: defaultStore ?? '');
    final noteController = TextEditingController();
    String? receiptImagePath;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2)))),
                      const SizedBox(height: 16),
                      Text('Xác nhận mua: ${dealItem.item.itemName}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [CurrencyInputFormatter()],
                        decoration: InputDecoration(
                          labelText: 'Giá thực tế *', suffixText: 'đ',
                          prefixIcon: const Icon(Icons.attach_money, color: Color(0xFFFF5232)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Số lượng *',
                          prefixIcon: const Icon(Icons.numbers, color: Color(0xFFFF5232)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: storeController,
                        decoration: InputDecoration(
                          labelText: 'Tên cửa hàng',
                          prefixIcon: const Icon(Icons.store, color: Color(0xFFFF5232)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: noteController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Ghi chú (tuỳ chọn)',
                          prefixIcon: const Icon(Icons.note_outlined, color: Color(0xFFFF5232)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF5232), width: 2)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Receipt photo
                      if (receiptImagePath == null)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picker = ImagePicker();
                                  final pickedFile = await picker.pickImage(source: ImageSource.camera);
                                  if (pickedFile != null) {
                                    setSheetState(() {
                                      receiptImagePath = pickedFile.path;
                                    });
                                  }
                                },
                                icon: const Icon(Icons.camera_alt, color: Color(0xFFFF5232)),
                                label: const Text('Chụp ảnh', style: TextStyle(color: Color(0xFFFF5232))),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFFF5232)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picker = ImagePicker();
                                  final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                                  if (pickedFile != null) {
                                    setSheetState(() {
                                      receiptImagePath = pickedFile.path;
                                    });
                                  }
                                },
                                icon: const Icon(Icons.photo_library, color: Color(0xFFFF5232)),
                                label: const Text('Tải ảnh', style: TextStyle(color: Color(0xFFFF5232))),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFFF5232)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: () {
                            setSheetState(() {
                              receiptImagePath = null;
                            });
                          },
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          label: const Text('Xóa ảnh đã chọn', style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                          ),
                        ),
                      if (receiptImagePath != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(receiptImagePath!), height: 100, fit: BoxFit.cover),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            final priceText = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
                            final price = double.tryParse(priceText);
                            final qty = int.tryParse(quantityController.text.trim());
                            if (price == null || price <= 0 || qty == null || qty <= 0) {
                              showTopSnackBar(context, 'Vui lòng nhập đầy đủ thông tin');
                              return;
                            }
                            final store = storeController.text.trim();
                            final note = noteController.text.trim();
                            final success = await viewModel.markAsPurchased(
                              itemId: dealItem.item.id,
                              actualPrice: price,
                              quantity: qty,
                              storeName: store.isEmpty ? null : store,
                              note: note.isEmpty ? null : note,
                              receiptImagePath: receiptImagePath,
                            );
                            if (context.mounted) {
                              Navigator.pop(context);
                              if (success) {
                                showTopSnackBar(context, 'Đã mua thành công!', backgroundColor: Colors.green);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5232),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Xác nhận mua', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();
    final currentIndex = homeViewModel.selectedNavIndex;
    final currentDataVersion = homeViewModel.dataVersion;
    final currentUserId = homeViewModel.currentUserId ?? 0;

    if ((currentIndex == 1 && _lastIndex != 1) || currentDataVersion != _dataVersion) {
      Future.microtask(() {
        if (mounted) {
          final vm = context.read<DealAlertViewModel>();
          if (vm.userId != currentUserId) {
            vm.updateUserId(currentUserId);
          } else {
            vm.loadDealAlerts();
          }
        }
      });
    }
    _lastIndex = currentIndex;
    _dataVersion = currentDataVersion;

    final viewModel = context.watch<DealAlertViewModel>();
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);
    final bestDeal = viewModel.bestDeal;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF5232),
        foregroundColor: Colors.white,
        title: const Text('Ưu đãi', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5232)))
          : viewModel.dealItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.price_check, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('Chưa có mặt hàng cần mua.\nHãy thêm mặt hàng trong danh mục trước!', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[500])),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Filter Chips
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      color: Colors.white,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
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
                    // Grouped Items
                    Expanded(
                      child: viewModel.groupedDealItems.isEmpty
                          ? Center(child: Text('Không có mặt hàng nào trong danh mục này', style: TextStyle(color: Colors.grey[500])))
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: viewModel.groupedDealItems.length,
                              itemBuilder: (context, index) {
                                final category = viewModel.groupedDealItems.keys.elementAt(index);
                                final items = viewModel.groupedDealItems[category]!;
                                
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
                                      ...items.map((dealItem) {
                                        final isBestDeal = bestDeal != null && bestDeal.item.id == dealItem.item.id;
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 12),
                                          child: GestureDetector(
                                            onTap: () => _showPriceCheckDialog(context, dealItem, viewModel),
                                            child: _buildDealCard(dealItem, currencyFormat, isBestDeal),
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

  Widget _buildDealCard(DealAlertItem dealItem, NumberFormat format, bool isBestDeal) {
    final item = dealItem.item;
    final latestCheck = dealItem.latestCheck;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: isBestDeal ? Colors.green : dealItem.statusColor.withValues(alpha: 0.3), width: isBestDeal ? 2 : 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Best Deal badge
          if (isBestDeal)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(12)),
              child: const Text('🔥 Best Deal Today', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          // Header row
          Row(
            children: [
              Expanded(child: Text(item.itemName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: dealItem.statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: dealItem.statusColor, width: 1),
                ),
                child: Text(dealItem.statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: dealItem.statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Price comparison
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Giá mục tiêu', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    const SizedBox(height: 2),
                    Text(format.format(item.targetPrice), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                  ],
                ),
              ),
              const Icon(Icons.compare_arrows, color: Colors.grey, size: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Giá kiểm tra', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    const SizedBox(height: 2),
                    Text(
                      latestCheck != null ? format.format(latestCheck.checkedPrice) : '—',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: latestCheck != null ? dealItem.statusColor : Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Difference row
          if (latestCheck != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: dealItem.statusColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Chênh lệch: ${dealItem.priceDifference >= 0 ? '+' : ''}${format.format(dealItem.priceDifference)}',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: dealItem.statusColor),
                  ),
                  Text(
                    '${dealItem.percentageDifference >= 0 ? '+' : ''}${dealItem.percentageDifference.toStringAsFixed(1)}%',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: dealItem.statusColor),
                  ),
                ],
              ),
            ),
          ],
          // Store name
          if (latestCheck?.storeName != null && latestCheck!.storeName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.store, size: 14, color: Colors.grey[400]),
              const SizedBox(width: 4),
              Text(latestCheck.storeName!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ]),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(Icons.touch_app, size: 14, color: Colors.grey[400]),
              const SizedBox(width: 4),
              Text('Nhấn để kiểm tra giá', style: TextStyle(fontSize: 11, color: Colors.grey[400])),
            ],
          ),
        ],
      ),
    );
  }
}
