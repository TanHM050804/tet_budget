import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/home/home_viewmodel.dart';
import '../../data/interfaces/repositories/auth_repository.dart';
import '../../domain/entities/category.dart';
import '../login_page.dart';
import 'category_detail_page.dart';
import 'deal_alert_page.dart';
import 'purchase_history_page.dart';
import 'analytics_page.dart';
import '../../utils/top_snackbar.dart';
import '../../utils/category_icon_utils.dart';
import '../../utils/currency_input_formatter.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<String> availableIcons = [
    // Food & Drink
    'restaurant', 'fastfood', 'local_cafe', 'local_bar', 'local_pizza', 'cake', 'icecream', 'bubble_chart',
    // Shopping & Tech
    'shopping_cart', 'shopping_bag', 'storefront', 'checkroom', 'card_giftcard', 'watch', 'phone_android', 'laptop_mac', 'headphones',
    // Transport
    'directions_bus', 'directions_car', 'flight', 'train', 'pedal_bike', 'two_wheeler', 'local_gas_station',
    // Entertainment
    'tv', 'movie', 'sports_esports', 'music_note', 'brush', 'palette', 'sports_soccer', 'festival',
    // Life & Home
    'home', 'chair', 'medical_services', 'local_hospital', 'school', 'child_care', 'pets', 'fitness_center', 'spa',
    // Finance
    'account_balance', 'account_balance_wallet', 'savings', 'payments', 'credit_card', 'request_quote', 'trending_up', 'trending_down', 'receipt_long',
    // Other
    'today', 'star', 'favorite', 'work', 'menu_book', 'eco', 'auto_awesome',
  ];

  void _showCreateCustomCategorySheet(BuildContext context, HomeViewModel viewModel) {
    String? selectedIcon;
    final nameController = TextEditingController();
    
    // Group icons logically
    final groupedIcons = {
      'Tài chính': ['account_balance', 'account_balance_wallet', 'savings', 'payments', 'credit_card', 'request_quote', 'trending_up', 'trending_down', 'receipt_long'],
      'Ăn uống': ['restaurant', 'fastfood', 'local_cafe', 'local_bar', 'local_pizza', 'cake', 'icecream', 'bubble_chart'],
      'Mua sắm': ['shopping_cart', 'shopping_bag', 'storefront', 'checkroom', 'card_giftcard', 'watch', 'phone_android', 'laptop_mac', 'headphones'],
      'Di chuyển': ['directions_bus', 'directions_car', 'flight', 'train', 'pedal_bike', 'two_wheeler', 'local_gas_station'],
      'Giải trí': ['tv', 'movie', 'sports_esports', 'music_note', 'brush', 'palette', 'sports_soccer', 'festival'],
      'Đời sống': ['home', 'chair', 'medical_services', 'local_hospital', 'school', 'child_care', 'pets', 'fitness_center', 'spa'],
      'Khác': ['today', 'star', 'favorite', 'work', 'menu_book', 'eco', 'auto_awesome'],
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.9,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE91E63), // Pink header
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Danh mục mới',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            if (nameController.text.trim().isEmpty || selectedIcon == null) {
                              showTopSnackBar(context, 'Vui lòng nhập tên và chọn icon');
                              return;
                            }
                            final error = await viewModel.addCustomCategoryType(nameController.text.trim(), selectedIcon!);
                            if (context.mounted) {
                              if (error != null) {
                                showTopSnackBar(context, error, backgroundColor: Colors.red);
                              } else {
                                Navigator.pop(context);
                                showTopSnackBar(context, 'Tạo danh mục thành công', backgroundColor: Colors.green);
                                // Return to the Add Category sheet
                                _showAddCategorySheet(context);
                              }
                            }
                          },
                          icon: const Icon(Icons.check, color: Color(0xFFE91E63)),
                        ),
                      ],
                    ),
                  ),

                  // Icon Grid
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: groupedIcons.entries.map((group) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              margin: const EdgeInsets.only(top: 8, bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                group.key,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 5,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: group.value.length,
                              itemBuilder: (context, index) {
                                final iconName = group.value[index];
                                final isSelected = selectedIcon == iconName;
                                final iconColor = CategoryIconUtils.getIconColor(iconName);

                                return GestureDetector(
                                  onTap: () {
                                    setSheetState(() {
                                      selectedIcon = iconName;
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isSelected 
                                          ? iconColor.withValues(alpha: 0.2) 
                                          : iconColor.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(16),
                                      border: isSelected 
                                          ? Border.all(color: iconColor, width: 2) 
                                          : null,
                                    ),
                                    child: Icon(
                                      CategoryIconUtils.getIconData(iconName),
                                      color: iconColor,
                                      size: 28,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      }).toList(),
                    ),
                  ),

                  // Bottom Input Bar (Pink)
                  Container(
                    padding: EdgeInsets.only(
                      left: 16, 
                      right: 16, 
                      top: 16, 
                      bottom: MediaQuery.of(context).viewInsets.bottom + 16
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE91E63), // Pink bottom
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            selectedIcon != null ? CategoryIconUtils.getIconData(selectedIcon!) : Icons.category,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextField(
                              controller: nameController,
                              style: const TextStyle(fontSize: 16),
                              decoration: InputDecoration(
                                hintText: 'Nhập tên danh mục mới...',
                                hintStyle: TextStyle(color: Colors.grey[400]),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAddCategorySheet(BuildContext context) {
    String? selectedName;
    String? selectedIcon;
    final budgetController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            // Watch the view model inside the StatefulBuilder to rebuild when custom categories change
            final viewModel = sheetContext.watch<HomeViewModel>();
            final options = viewModel.allCategoryOptions;

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF5232),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Thêm danh mục',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            if (selectedName == null || budgetController.text.isEmpty) {
                              showTopSnackBar(context, 'Vui lòng chọn danh mục và nhập ngân sách');
                              return;
                            }
                            final budgetText = budgetController.text.replaceAll(RegExp(r'[^0-9]'), '');
                            final budget = double.tryParse(budgetText) ?? 0;
                            if (budget <= 0) {
                              showTopSnackBar(context, 'Ngân sách phải lớn hơn 0');
                              return;
                            }
                            
                            final success = await viewModel.addCategory(
                              selectedName!,
                              selectedIcon!,
                              budget,
                            );
                            if (context.mounted) {
                              if (success) {
                                Navigator.pop(context);
                                showTopSnackBar(context, 'Thêm danh mục thành công!', backgroundColor: Colors.green);
                              } else {
                                showTopSnackBar(context, 'Có lỗi xảy ra khi thêm danh mục', backgroundColor: Colors.red);
                              }
                            }
                          },
                          icon: const Icon(Icons.check, color: Color(0xFFFF5232)),
                        ),
                      ],
                    ),
                  ),

                  // Category Grid
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: options.length + 1, // +1 for the Add New button
                        itemBuilder: (context, index) {
                          if (index == options.length) {
                            // Add New button
                            return GestureDetector(
                              onTap: () {
                                  Navigator.pop(context); // Close the Add Category sheet first
                                  _showCreateCustomCategorySheet(context, viewModel);
                                },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.add, color: Color(0xFFFF5232)),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Tạo mới',
                                      style: TextStyle(fontSize: 11, color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          final option = options[index];
                          final isSelected = selectedName == option['name'];
                          final isCustom = option['isCustom'] == true;
                          final iconColor = CategoryIconUtils.getIconColor(option['icon']);
                          
                          return GestureDetector(
                            onTap: () {
                              setSheetState(() {
                                selectedName = option['name'];
                                selectedIcon = option['icon'];
                              });
                            },
                            onLongPress: () {
                              if (isCustom) {
                                showDialog(
                                  context: context, 
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Xóa danh mục?'),
                                    content: Text('Bạn có muốn xóa danh mục "${option['name']}" không?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                                      TextButton(
                                        onPressed: () async {
                                          Navigator.pop(ctx);
                                          final success = await viewModel.deleteCustomCategoryType(option['id']);
                                          if (success && selectedName == option['name']) {
                                            setSheetState(() {
                                              selectedName = null;
                                              selectedIcon = null;
                                            });
                                          }
                                        },
                                        child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                                      ),
                                    ]
                                  )
                                );
                              }
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? iconColor.withValues(alpha: 0.15)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                    border: isSelected
                                        ? Border.all(color: iconColor, width: 2)
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: isSelected ? Colors.transparent : iconColor.withValues(alpha: 0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          CategoryIconUtils.getIconData(option['icon']),
                                          size: 28,
                                          color: iconColor,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        option['name'],
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                          color: isSelected
                                              ? iconColor
                                              : Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                if (isCustom)
                                  const Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Icon(Icons.star, size: 10, color: Colors.amber),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Budget Input
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom: MediaQuery.of(context).viewInsets.bottom > 0
                          ? MediaQuery.of(context).viewInsets.bottom + 16
                          : 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF5232),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            selectedIcon != null
                                ? CategoryIconUtils.getIconData(selectedIcon!)
                                : Icons.wallet_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextField(
                              controller: budgetController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [CurrencyInputFormatter()],
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Nhập ngân sách...',
                                hintStyle: TextStyle(color: Colors.grey[400]),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'đ',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: viewModel.selectedNavIndex,
        children: [
          _buildHomeContent(context, viewModel, currencyFormat), // Tab 0
          DealAlertPage(userId: viewModel.currentUserId ?? 0),   // Tab 1
          PurchaseHistoryPage(userId: viewModel.currentUserId ?? 0), // Tab 2
          AnalyticsPage(userId: viewModel.currentUserId ?? 0),   // Tab 3
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: viewModel.selectedNavIndex == 0 ? Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: FloatingActionButton(
          onPressed: () => _showAddCategorySheet(context),
          backgroundColor: const Color(0xFFFF5232),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ) : null,
      bottomNavigationBar: _buildBottomNav(context, viewModel),
    );
  }

  Widget _buildHomeContent(BuildContext context, HomeViewModel viewModel, NumberFormat currencyFormat) {
    return Stack(
      children: [
        // Background accents
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5232).withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          top: 250,
          left: -150,
          child: Container(
            width: 350,
            height: 350,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5232).withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
          ),
        ),

        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  "Xin chào ${viewModel.username}",
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFFFF5232),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    children: [
                      TextSpan(text: "Budget "),
                      TextSpan(
                        text: "Tet",
                        style: TextStyle(color: Color(0xFFFF5232)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Summary Card
                _buildSummaryCard(viewModel, currencyFormat),

                const SizedBox(height: 40),

                const Text(
                  "DANH MỤC",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 20),

                // Category List from DB
                Expanded(
                  child: viewModel.categories.isEmpty
                      ? Center(
                          child: Text(
                            viewModel.isLoading ? 'Đang tải...' : 'Chưa có danh mục nào.\nNhấn nút + để thêm mới!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[500], fontSize: 16),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount: viewModel.categories.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final cat = viewModel.categories[index];
                            return _buildCategoryItem(context, cat, currencyFormat, viewModel);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(HomeViewModel viewModel, NumberFormat format) {
    final remaining = viewModel.remainingBudget;
    final remainColor = remaining > 0 ? Colors.green : (remaining == 0 ? Colors.amber[700]! : Colors.red);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias, // ADDED: Clips all children to bounds perfectly
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Tổng ngân sách",
                      style: TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w500),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5232).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        viewModel.currentMonthYear,
                        style: const TextStyle(fontSize: 12, color: Color(0xFFFF5232), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  format.format(viewModel.totalBudget),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 16),
                // Actual + Remaining row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFF5232), shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              const Text("Đã chi", style: TextStyle(fontSize: 12, color: Colors.black45)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            format.format(viewModel.totalActualSpending),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFF5232)),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 40, color: Colors.grey[300]),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(width: 8, height: 8, decoration: BoxDecoration(color: remainColor, shape: BoxShape.circle)),
                                const SizedBox(width: 6),
                                const Text("Còn lại", style: TextStyle(fontSize: 12, color: Colors.black45)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              format.format(remaining),
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: remainColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Progress bar at the bottom
          LinearProgressIndicator(
            value: viewModel.totalBudget > 0 ? (viewModel.totalActualSpending / viewModel.totalBudget).clamp(0.0, 1.0) : 0,
            minHeight: 6,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              viewModel.totalActualSpending > viewModel.totalBudget
                  ? Colors.red
                  : viewModel.totalActualSpending == viewModel.totalBudget
                      ? Colors.amber[700]!
                      : const Color(0xFF4CAF50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, Category category, NumberFormat format, HomeViewModel viewModel) {
    final spent = viewModel.getSpendingForCategory(category.id);
    final budget = category.budget;
    final progress = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final Color spentColor;
    if (spent > budget) {
      spentColor = Colors.red;
    } else if (spent == budget && spent > 0) {
      spentColor = Colors.amber[700]!;
    } else {
      spentColor = const Color(0xFF4CAF50);
    }

    return Dismissible(
      key: Key('cat_${category.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Xóa danh mục?'),
            content: Text('Bạn muốn xóa "${category.name}"?'),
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
        await viewModel.deleteCategory(category.id);
      },
      child: GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CategoryDetailPage(
                category: category,
                userId: viewModel.currentUserId ?? 0,
              ),
            ),
          );
          // Refresh categories and spending after returning
          viewModel.loadCategories();
          viewModel.loadCategorySpending();
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: CategoryIconUtils.getIconColor(category.icon).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          CategoryIconUtils.getIconData(category.icon),
                          color: CategoryIconUtils.getIconColor(category.icon),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('EEE dd.MM.yyyy').format(DateTime.now()),
                              style: const TextStyle(fontSize: 12, color: Colors.black38),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            format.format(budget),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'đã chi: ${format.format(spent)}',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: spentColor),
                          ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
                    ],
                  ),
                ),
                // Progress bar at the bottom of the card
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(spentColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, HomeViewModel viewModel) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(context, Icons.home, 0, viewModel),
          _buildNavItem(context, Icons.price_check, 1, viewModel),
          _buildNavItem(context, Icons.history, 2, viewModel),
          _buildNavItem(context, Icons.bar_chart, 3, viewModel),
          _buildNavItem(context, Icons.logout_outlined, 4, viewModel),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, int index, HomeViewModel viewModel) {
    final isSelected = viewModel.selectedNavIndex == index;
    return GestureDetector(
      onTap: () async {
        if (index == 4) {
          // Logout
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Đăng xuất'),
              content: const Text('Bạn có muốn đăng xuất không?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await context.read<AuthRepository>().logout();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                        (route) => false,
                      );
                    }
                  },
                  child: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        } else {
          // Update selected tab index and trigger refresh for specific tabs
          viewModel.onNavTap(index);
          if (index == 0) {
            // When returning to home, refresh spending in case changes occurred
            viewModel.loadCategorySpending();
          }
        }
      },
      child: Icon(
        icon,
        size: 30,
        color: isSelected ? const Color(0xFFFF5232) : Colors.black26,
      ),
    );
  }
}
