import 'package:flutter/material.dart';

import '../models/app_transaction.dart';

class TransactionListItem extends StatelessWidget {
  final AppTransaction transaction;
  final VoidCallback? onDelete;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(
          transaction.category.isNotEmpty
              ? transaction.category[0].toUpperCase()
              : '?',
        ),
      ),
      title: Text(
        transaction.description.isEmpty
            ? transaction.category
            : transaction.description,
      ),
      subtitle: Text(
        '${transaction.category} • ${_formatDate(transaction.date)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${transaction.amount.toStringAsFixed(0)} đ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
