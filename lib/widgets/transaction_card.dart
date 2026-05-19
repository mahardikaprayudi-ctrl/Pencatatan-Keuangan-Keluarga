import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transaction.dart';

class TransactionCard extends StatelessWidget {
  const TransactionCard({super.key, required this.transaction, this.onDelete});

  final Transaction transaction;
  final VoidCallback? onDelete;

  static const incomeColor = Color(0xFF1D9E75);
  static const expenseColor = Color(0xFFD85A30);

  @override
  Widget build(BuildContext context) {
    final typeColor = transaction.isIncome ? incomeColor : expenseColor;
    final amountFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormatter = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
    final sign = transaction.isIncome ? '+' : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE9ECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        transaction.category,
                        style: TextStyle(
                          color: typeColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      dateFormatter.format(transaction.date),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (transaction.desc.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    transaction.desc,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.black87),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$sign${amountFormatter.format(transaction.amount)}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: typeColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (onDelete != null) ...[
                const SizedBox(height: 12),
                IconButton.filledTonal(
                  tooltip: 'Hapus transaksi',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  color: expenseColor,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
