import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../widgets/category_bar_chart.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_card.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  static const incomeColor = Color(0xFF1D9E75);
  static const expenseColor = Color(0xFFD85A30);

  void _moveMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final todayFormatter = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
    final monthFormatter = DateFormat('MMMM yyyy', 'id_ID');

    return SafeArea(
      child: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          final income = provider.totalIncome(_selectedMonth);
          final expense = provider.totalExpense(_selectedMonth);
          final balance = provider.balance(_selectedMonth);
          final latest = provider.latestTransactions();

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Buku Kas Keluarga',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        todayFormatter.format(DateTime.now()),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _MonthNavigator(
                        label: monthFormatter.format(_selectedMonth),
                        onPrevious: () => _moveMonth(-1),
                        onNext: () => _moveMonth(1),
                      ),
                      const SizedBox(height: 18),
                      SummaryCard(
                        title: 'Total Pemasukan',
                        amount: income,
                        color: incomeColor,
                        icon: Icons.south_west,
                      ),
                      const SizedBox(height: 12),
                      SummaryCard(
                        title: 'Total Pengeluaran',
                        amount: expense,
                        color: expenseColor,
                        icon: Icons.north_east,
                      ),
                      const SizedBox(height: 12),
                      SummaryCard(
                        title: 'Saldo Bulan Ini',
                        amount: balance,
                        color: balance >= 0 ? incomeColor : expenseColor,
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Pengeluaran per Kategori',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CategoryBarChart(
                        data: provider.expenseByCategory(_selectedMonth),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        '3 Transaksi Terakhir',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
              if (latest.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverToBoxAdapter(
                    child: _EmptyState(
                      text:
                          'Belum ada transaksi. Mulai catat pemasukan atau pengeluaran.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverList.builder(
                    itemCount: latest.length,
                    itemBuilder: (context, index) {
                      return TransactionCard(transaction: latest[index]);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MonthNavigator extends StatelessWidget {
  const _MonthNavigator({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: 'Bulan sebelumnya',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Bulan berikutnya',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Colors.black54,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
