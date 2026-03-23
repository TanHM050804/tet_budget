import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/shopping_item.dart';

class ItemDetailPage extends StatelessWidget {
  final ShoppingItem item;

  const ItemDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0);
    final totalCost = item.targetPrice * item.quantity;

    String formattedDate;
    try {
      final date = DateTime.parse(item.createdAt);
      formattedDate = DateFormat('EEEE, dd/MM/yyyy – HH:mm').format(date);
    } catch (_) {
      formattedDate = item.createdAt;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF5232),
        foregroundColor: Colors.white,
        title: const Text('Chi tiết mặt hàng', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF5232), Color(0xFFFF7961)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF5232).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.shopping_bag, color: Colors.white, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    item.itemName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tổng chi: ${currencyFormat.format(totalCost)}',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Detail rows
            _buildDetailRow(Icons.attach_money, 'Đơn giá', currencyFormat.format(item.targetPrice)),
            _buildDetailRow(Icons.numbers, 'Số lượng', '${item.quantity}'),
            _buildDetailRow(Icons.calculate_outlined, 'Tổng chi dự kiến', currencyFormat.format(totalCost)),
            _buildDetailRow(Icons.calendar_today, 'Ngày tạo', formattedDate),
            if (item.note != null && item.note!.isNotEmpty)
              _buildDetailRow(Icons.note_outlined, 'Ghi chú', item.note!),
            _buildDetailRow(Icons.info_outline, 'Trạng thái', item.status),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFF5232), size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
