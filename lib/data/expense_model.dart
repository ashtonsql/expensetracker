class Expense {
  final int? id;
  final DateTime date; // spent date
  final String category;
  final String name;
  final String store;
  final double amount; // per item (each row is one item)
  final String? receiptPath;

  const Expense({
    this.id,
    required this.date,
    required this.category,
    required this.name,
    required this.store,
    required this.amount,
    this.receiptPath,
  });

  String get yyyyMm => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';
  String get yyyyMmDd =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
