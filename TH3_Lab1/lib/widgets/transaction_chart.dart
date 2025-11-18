import 'dart:math';
import 'package:flutter/material.dart';

import '../models/app_transaction.dart';

class TransactionChart extends StatelessWidget {
  final List<AppTransaction> transactions;

  const TransactionChart({super.key, required this.transactions});

  Map<String, double> _calculateData() {
    final Map<String, double> result = {};

    for (final tx in transactions) {
      result[tx.category] = (result[tx.category] ?? 0) + tx.amount;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Chưa có dữ liệu chi tiêu'),
      );
    }

    final data = _calculateData();
    final total = data.values.fold<double>(0, (sum, v) => sum + v);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Biểu đồ chi tiêu theo danh mục',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: CustomPaint(
                painter: _PieChartPainter(data),
                child: Center(
                  child: Text(
                    '${total.toStringAsFixed(0)} đ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: data.entries.map((e) {
                final percent = (e.value / total * 100).toStringAsFixed(1);
                final color = _PieChartPainter.categoryColor(e.key);
                return Chip(
                  label: Text('${e.key}: $percent%'),
                  backgroundColor: color.withOpacity(0.15),
                  avatar: CircleAvatar(backgroundColor: color, radius: 6),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final Map<String, double> data;

  _PieChartPainter(this.data);

  static Color categoryColor(String category) {
    switch (category) {
      case 'Ăn uống':
        return Colors.orange;
      case 'Đi lại':
        return Colors.blue;
      case 'Giải trí':
        return Colors.purple;
      case 'Nhà cửa':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold<double>(0, (sum, v) => sum + v);
    if (total <= 0) return;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final center = rect.center;
    final radius = min(size.width, size.height) / 2.5;

    var startAngle = -pi / 2;
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    data.forEach((category, value) {
      final sweepAngle = 2 * pi * (value / total);
      paint.color = categoryColor(category);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      startAngle += sweepAngle;
    });
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}
