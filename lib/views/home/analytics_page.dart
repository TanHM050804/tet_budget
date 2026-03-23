import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/home/analytics_viewmodel.dart';
import '../../data/interfaces/repositories/category_repository.dart';
import '../../viewmodels/home/home_viewmodel.dart';

class AnalyticsPage extends StatelessWidget {
  final int userId;

  const AnalyticsPage({super.key, required this.userId});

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

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AnalyticsViewModel(
        userId: userId,
        categoryRepository: context.read<CategoryRepository>(),
      ),
      child: const _AnalyticsBody(),
    );
  }
}

class _AnalyticsBody extends StatefulWidget {
  const _AnalyticsBody();

  @override
  State<_AnalyticsBody> createState() => _AnalyticsBodyState();
}

class _AnalyticsBodyState extends State<_AnalyticsBody> with SingleTickerProviderStateMixin {
  double _rotationAngle = 0.0;
  int? _selectedIndex;
  late AnimationController _animController;
  late Animation<double> _popAnimation;
  int _lastIndex = -1;
  int _dataVersion = -1;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _popAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
    _animController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details, Offset center) {
    final touchPos = details.localPosition;
    final prevPos = touchPos - details.delta;
    final prevAngle = atan2(prevPos.dy - center.dy, prevPos.dx - center.dx);
    final currAngle = atan2(touchPos.dy - center.dy, touchPos.dx - center.dx);
    setState(() {
      _rotationAngle += currAngle - prevAngle;
    });
  }

  void _onTapUp(TapUpDetails details, Offset center, List<CategorySpendingItem> items, double total) {
    if (total <= 0) return;

    final touchPos = details.localPosition;
    final dx = touchPos.dx - center.dx;
    final dy = touchPos.dy - center.dy;
    final dist = sqrt(dx * dx + dy * dy);

    // Only register taps on the donut ring
    const outerRadius = 100.0;
    const innerRadius = 65.0;
    if (dist < innerRadius || dist > outerRadius + 20) {
      setState(() => _selectedIndex = null);
      _animController.reverse();
      return;
    }

    double tapAngle = atan2(dy, dx) - _rotationAngle;
    // Normalize to 0..2π starting from top (-π/2)
    tapAngle = tapAngle + pi / 2;
    while (tapAngle < 0) tapAngle += 2 * pi;
    while (tapAngle >= 2 * pi) tapAngle -= 2 * pi;

    double cumulative = 0;
    for (int i = 0; i < items.length; i++) {
      if (items[i].spent <= 0) continue;
      final sweep = (items[i].spent / total) * 2 * pi;
      if (tapAngle >= cumulative && tapAngle < cumulative + sweep) {
        setState(() {
          if (_selectedIndex == i) {
            _selectedIndex = null;
            _animController.reverse();
          } else {
            _selectedIndex = i;
            _animController.forward(from: 0);
          }
        });
        return;
      }
      cumulative += sweep;
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();
    final currentIndex = homeViewModel.selectedNavIndex;
    final currentDataVersion = homeViewModel.dataVersion;
    final currentUserId = homeViewModel.currentUserId ?? 0;

    if ((currentIndex == 3 && _lastIndex != 3) || currentDataVersion != _dataVersion) {
      Future.microtask(() {
        if (mounted) {
          final vm = context.read<AnalyticsViewModel>();
          if (vm.userId != currentUserId) {
            vm.updateUserId(currentUserId);
          } else {
            vm.loadData();
          }
        }
      });
    }
    _lastIndex = currentIndex;
    _dataVersion = currentDataVersion;

    final viewModel = context.watch<AnalyticsViewModel>();
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF5232),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Phân tích', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 16),
            IconButton(
              onPressed: () {
                viewModel.previousMonth();
                setState(() => _selectedIndex = null);
              },
              icon: const Icon(Icons.chevron_left, color: Colors.white),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 4),
            Text(
              '${viewModel.selectedMonth}/${viewModel.selectedYear}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: () {
                viewModel.nextMonth();
                setState(() => _selectedIndex = null);
              },
              icon: const Icon(Icons.chevron_right, color: Colors.white),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5232)))
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  _buildDonutChart(viewModel, currencyFormat),
                  const SizedBox(height: 8),
                  _buildCategoryList(viewModel, currencyFormat),
                  const SizedBox(height: 24),
                  _buildDailySpending(viewModel, currencyFormat),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildDonutChart(AnalyticsViewModel viewModel, NumberFormat format) {
    const chartSize = 260.0;
    final center = const Offset(chartSize / 2, chartSize / 2);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Theo thể loại',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFF5232),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: chartSize,
            width: chartSize,
            child: viewModel.totalSpending == 0
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pie_chart_outline, size: 60, color: Colors.grey[300]),
                        const SizedBox(height: 8),
                        Text('Chưa có dữ liệu', style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  )
                : GestureDetector(
                    onPanUpdate: (details) => _onPanUpdate(details, center),
                    onTapUp: (details) => _onTapUp(
                      details, center, viewModel.categorySpending, viewModel.totalSpending,
                    ),
                    child: CustomPaint(
                      size: const Size(chartSize, chartSize),
                      painter: _DonutChartPainter(
                        items: viewModel.categorySpending,
                        totalSpending: viewModel.totalSpending,
                        rotationAngle: _rotationAngle,
                        selectedIndex: _selectedIndex,
                        popValue: _popAnimation.value,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Tổng chi phí',
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Text(
                              format.format(viewModel.totalSpending),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(AnalyticsViewModel viewModel, NumberFormat format) {
    if (viewModel.categorySpending.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(viewModel.categorySpending.length, (index) {
          final item = viewModel.categorySpending[index];
          final isSelected = _selectedIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                if (_selectedIndex == index) {
                  _selectedIndex = null;
                  _animController.reverse();
                } else {
                  _selectedIndex = index;
                  _animController.forward(from: 0);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? item.color.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: isSelected ? 0.25 : 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      AnalyticsPage._getIconData(item.category.icon),
                      color: item.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.category.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? item.color : Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${item.percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? item.color : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    format.format(item.spent),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? item.color : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDailySpending(AnalyticsViewModel viewModel, NumberFormat format) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_today, color: Color(0xFFFF5232), size: 20),
              SizedBox(width: 8),
              Text(
                'Chi tiêu trong ngày',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (viewModel.dailySpending.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Chưa có chi tiêu trong tháng này',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ),
            )
          else
            ...viewModel.dailySpending.map((item) {
              final dateStr = _formatDate(item.date);
              final isToday = item.date == DateFormat('yyyy-MM-dd').format(DateTime.now());
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isToday
                      ? const Color(0xFFFF5232).withValues(alpha: 0.08)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: isToday
                      ? Border.all(color: const Color(0xFFFF5232).withValues(alpha: 0.3))
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isToday
                            ? const Color(0xFFFF5232).withValues(alpha: 0.15)
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isToday ? Icons.today : Icons.calendar_month,
                        color: isToday ? const Color(0xFFFF5232) : Colors.grey,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateStr,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                              color: isToday ? const Color(0xFFFF5232) : Colors.black87,
                            ),
                          ),
                          if (isToday)
                            const Text('Hôm nay',
                                style: TextStyle(fontSize: 11, color: Color(0xFFFF5232))),
                        ],
                      ),
                    ),
                    Text(
                      format.format(item.total),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isToday ? const Color(0xFFFF5232) : Colors.black87,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }
}

// ─── Interactive Donut Chart Painter ───
class _DonutChartPainter extends CustomPainter {
  final List<CategorySpendingItem> items;
  final double totalSpending;
  final double rotationAngle;
  final int? selectedIndex;
  final double popValue;

  // A map of icon name → codePoint for drawing icons on canvas
  static final Map<String, int> _iconCodePoints = {
    'restaurant': Icons.restaurant.codePoint,
    'today': Icons.today.codePoint,
    'directions_bus': Icons.directions_bus.codePoint,
    'tv': Icons.tv.codePoint,
    'home': Icons.home_outlined.codePoint,
    'card_giftcard': Icons.card_giftcard.codePoint,
    'phone_android': Icons.phone_android.codePoint,
    'checkroom': Icons.checkroom.codePoint,
    'movie': Icons.movie.codePoint,
    'brush': Icons.brush.codePoint,
    'medical_services': Icons.medical_services.codePoint,
    'school': Icons.school.codePoint,
    'child_care': Icons.child_care.codePoint,
    'pets': Icons.pets.codePoint,
    'flight': Icons.flight.codePoint,
    'shopping_cart': Icons.shopping_cart.codePoint,
    'star': Icons.star.codePoint,
    'favorite': Icons.favorite.codePoint,
    'work': Icons.work.codePoint,
    'local_cafe': Icons.local_cafe.codePoint,
    'fastfood': Icons.fastfood.codePoint,
    'train': Icons.train.codePoint,
    'sports_esports': Icons.sports_esports.codePoint,
    'fitness_center': Icons.fitness_center.codePoint,
    'laptop_mac': Icons.laptop_mac.codePoint,
    'menu_book': Icons.menu_book.codePoint,
    'music_note': Icons.music_note.codePoint,
    'category': Icons.category.codePoint,
  };

  _DonutChartPainter({
    required this.items,
    required this.totalSpending,
    required this.rotationAngle,
    this.selectedIndex,
    this.popValue = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final center = Offset(centerX, centerY);
    const outerRadius = 100.0;
    const strokeWidth = 35.0;
    final arcRadius = outerRadius - strokeWidth / 2;
    const popOffset = 12.0;

    double startAngle = -pi / 2 + rotationAngle;

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.spent <= 0) continue;

      final sweepAngle = (item.spent / totalSpending) * 2 * pi;
      final isSelected = selectedIndex == i;
      final pop = isSelected ? popValue * popOffset : 0.0;

      // Offset the arc center when selected (pop out effect)
      final midAngle = startAngle + sweepAngle / 2;
      final arcCenter = Offset(
        centerX + pop * cos(midAngle),
        centerY + pop * sin(midAngle),
      );

      final rect = Rect.fromCircle(center: arcCenter, radius: arcRadius);

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? strokeWidth + 4 : strokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = item.color;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

      // Draw icon + percentage on the arc for segments >= 3%
      if (item.percentage >= 3) {
        final iconAngle = midAngle;
        final iconRadius = outerRadius + 18 + pop;
        final iconX = centerX + iconRadius * cos(iconAngle) + pop * cos(midAngle);
        final iconY = centerY + iconRadius * sin(iconAngle) + pop * sin(midAngle);

        // Draw circle background for icon
        final bgPaint = Paint()
          ..color = item.color.withValues(alpha: 0.15)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(iconX, iconY), 16, bgPaint);

        // Draw the icon using TextPainter with MaterialIcons font
        final iconCodePoint = _iconCodePoints[item.category.icon] ?? _iconCodePoints['category']!;
        final iconPainter = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(iconCodePoint),
            style: TextStyle(
              fontFamily: 'MaterialIcons',
              fontSize: 16,
              color: item.color,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        );
        iconPainter.layout();
        iconPainter.paint(
          canvas,
          Offset(iconX - iconPainter.width / 2, iconY - iconPainter.height / 2),
        );

        // Draw percentage label
        final pctAngle = midAngle;
        final pctRadius = outerRadius + 36 + pop;
        final pctX = centerX + pctRadius * cos(pctAngle) + pop * cos(midAngle);
        final pctY = centerY + pctRadius * sin(pctAngle) + pop * sin(midAngle);

        final textPainter = TextPainter(
          text: TextSpan(
            text: '${item.percentage.toStringAsFixed(0)}%',
            style: TextStyle(
              color: item.color,
              fontSize: isSelected ? 13 : 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(pctX - textPainter.width / 2, pctY - textPainter.height / 2),
        );
      }

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.rotationAngle != rotationAngle ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.popValue != popValue ||
        oldDelegate.items != items;
  }
}
