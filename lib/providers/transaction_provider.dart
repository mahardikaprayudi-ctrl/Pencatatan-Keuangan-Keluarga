import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/transaction.dart';

class TransactionProvider extends ChangeNotifier {
  TransactionProvider(this._box) {
    _transactions = _sorted(_box.values.toList());
  }

  final Box<Transaction> _box;
  List<Transaction> _transactions = [];

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  Future<void> addTransaction(Transaction transaction) async {
    await _box.put(transaction.id, transaction);
    _transactions = _sorted(_box.values.toList());
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    await _box.delete(id);
    _transactions = _sorted(_box.values.toList());
    notifyListeners();
  }

  List<Transaction> byMonth(DateTime month, {String filter = 'all'}) {
    return _transactions.where((transaction) {
      final sameMonth =
          transaction.date.year == month.year &&
          transaction.date.month == month.month;
      final sameType =
          filter == 'all' ||
          (filter == 'income' && transaction.isIncome) ||
          (filter == 'expense' && transaction.isExpense);
      return sameMonth && sameType;
    }).toList();
  }

  List<Transaction> latestTransactions({int limit = 3}) {
    return _transactions.take(limit).toList();
  }

  double totalIncome(DateTime month) {
    return byMonth(month)
        .where((transaction) => transaction.isIncome)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }

  double totalExpense(DateTime month) {
    return byMonth(month)
        .where((transaction) => transaction.isExpense)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }

  double balance(DateTime month) {
    return totalIncome(month) - totalExpense(month);
  }

  Map<String, double> expenseByCategory(DateTime month) {
    final result = <String, double>{};
    for (final transaction in byMonth(month).where((item) => item.isExpense)) {
      result.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    final entries = result.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  List<Transaction> _sorted(List<Transaction> items) {
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }
}
