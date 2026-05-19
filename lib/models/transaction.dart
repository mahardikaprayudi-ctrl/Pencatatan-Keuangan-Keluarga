import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
class Transaction {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final DateTime date;

  @HiveField(6)
  final String desc;

  const Transaction({
    required this.id,
    required this.type,
    required this.name,
    required this.amount,
    required this.category,
    required this.date,
    required this.desc,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
}
