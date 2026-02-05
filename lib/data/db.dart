import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'expense_model.dart';
import 'sale_model.dart';

class AppDb {
  AppDb._(this._db);
  final Database _db;

  static AppDb? _instance;

  static Future<AppDb> get instance async {
    if (_instance != null) return _instance!;
    final db = await _open();
    _instance = AppDb._(db);
    await _instance!._init();
    return _instance!;
  }

  static Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = File('${dir.path}/app_data.db');
    return sqlite3.open(path.path);
  }

  Future<void> _init() async {
    // Expenses
    _db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        spent_date TEXT NOT NULL,
        category TEXT NOT NULL,
        name TEXT NOT NULL,
        store TEXT NOT NULL,
        amount REAL NOT NULL,
        receipt_path TEXT
      );
    ''');

    // Sales (new installs)
    _db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_date TEXT NOT NULL,
        sale_type TEXT NOT NULL,
        customer TEXT NOT NULL,
        product TEXT NOT NULL,
        channel TEXT NOT NULL,
        revenue REAL NOT NULL,
        quantity INTEGER NOT NULL
      );
    ''');

    // Migration: ensure sale_type exists on older DBs
    await _ensureSalesSaleTypeColumn();
  }

  Future<void> _ensureSalesSaleTypeColumn() async {
    final info = _db.select("PRAGMA table_info('sales')");
    final cols = info.map((r) => (r['name'] as String).toLowerCase()).toSet();

    if (!cols.contains('sale_type')) {
      _db.execute("ALTER TABLE sales ADD COLUMN sale_type TEXT NOT NULL DEFAULT 'Course'");
    }
  }

  // ---------- Expenses ----------
  Future<int> insertExpense(Expense e) async {
    final stmt = _db.prepare('''
      INSERT INTO expenses (spent_date, category, name, store, amount, receipt_path)
      VALUES (?, ?, ?, ?, ?, ?)
    ''');
    stmt.execute([e.yyyyMmDd, e.category, e.name, e.store, e.amount, e.receiptPath]);
    stmt.dispose();

    return _db.select('SELECT last_insert_rowid() AS id').first['id'] as int;
  }

  Future<void> deleteExpense(int id) async {
    final stmt = _db.prepare('DELETE FROM expenses WHERE id = ?');
    stmt.execute([id]);
    stmt.dispose();
  }

  Future<List<Expense>> listExpenses({String? monthFilter}) async {
    final rows = monthFilter == null
        ? _db.select('SELECT * FROM expenses ORDER BY spent_date DESC, id DESC LIMIT 2000')
        : _db.select(
            'SELECT * FROM expenses WHERE substr(spent_date,1,7)=? ORDER BY spent_date DESC, id DESC LIMIT 2000',
            [monthFilter],
          );

    return rows.map((r) {
      final spent = DateTime.parse(r['spent_date'] as String);
      return Expense(
        id: r['id'] as int,
        date: spent,
        category: r['category'] as String,
        name: r['name'] as String,
        store: r['store'] as String,
        amount: (r['amount'] as num).toDouble(),
        receiptPath: r['receipt_path'] as String?,
      );
    }).toList();
  }

  Future<Map<String, double>> monthlyExpenseTotalsLast12() async {
    final rows = _db.select('''
      SELECT substr(spent_date,1,7) AS ym, SUM(amount) AS total
      FROM expenses
      GROUP BY ym
      ORDER BY ym DESC
      LIMIT 12
    ''');

    final map = <String, double>{};
    for (final r in rows) {
      map[r['ym'] as String] = (r['total'] as num).toDouble();
    }
    final keys = map.keys.toList()..sort();
    return {for (final k in keys) k: map[k]!};
  }

  Future<double> sumExpenses({String? monthFilter}) async {
    final rows = monthFilter == null
        ? _db.select('SELECT COALESCE(SUM(amount),0) AS s FROM expenses')
        : _db.select(
            'SELECT COALESCE(SUM(amount),0) AS s FROM expenses WHERE substr(spent_date,1,7)=?',
            [monthFilter],
          );
    return (rows.first['s'] as num).toDouble();
  }

  List<List<Object?>> exportExpensesRows({String? monthFilter}) {
    final rows = monthFilter == null
        ? _db.select(
            'SELECT id, spent_date, category, name, store, amount, receipt_path FROM expenses ORDER BY spent_date DESC, id DESC',
          )
        : _db.select(
            'SELECT id, spent_date, category, name, store, amount, receipt_path FROM expenses WHERE substr(spent_date,1,7)=? ORDER BY spent_date DESC, id DESC',
            [monthFilter],
          );

    return rows
        .map((r) => [
              r['id'],
              r['spent_date'],
              r['category'],
              r['name'],
              r['store'],
              r['amount'],
              r['receipt_path'],
            ])
        .toList();
  }

  // ---------- Sales ----------
  Future<int> insertSale(Sale s) async {
    final stmt = _db.prepare('''
      INSERT INTO sales (sale_date, sale_type, customer, product, channel, revenue, quantity)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    ''');
    stmt.execute([s.yyyyMmDd, s.saleType, s.customer, s.product, s.channel, s.revenue, s.quantity]);
    stmt.dispose();

    return _db.select('SELECT last_insert_rowid() AS id').first['id'] as int;
  }

  Future<void> deleteSale(int id) async {
    final stmt = _db.prepare('DELETE FROM sales WHERE id = ?');
    stmt.execute([id]);
    stmt.dispose();
  }

  Future<List<Sale>> listSales({String? monthFilter}) async {
    final rows = monthFilter == null
        ? _db.select('SELECT * FROM sales ORDER BY sale_date DESC, id DESC LIMIT 2000')
        : _db.select(
            'SELECT * FROM sales WHERE substr(sale_date,1,7)=? ORDER BY sale_date DESC, id DESC LIMIT 2000',
            [monthFilter],
          );

    return rows.map((r) {
      final d = DateTime.parse(r['sale_date'] as String);
      return Sale(
        id: r['id'] as int,
        date: d,
        saleType: (r['sale_type'] as String?) ?? 'Course',
        customer: r['customer'] as String,
        product: r['product'] as String,
        channel: r['channel'] as String,
        revenue: (r['revenue'] as num).toDouble(),
        quantity: (r['quantity'] as num).toInt(),
      );
    }).toList();
  }

  Future<double> sumRevenue({String? monthFilter}) async {
    final rows = monthFilter == null
        ? _db.select('SELECT COALESCE(SUM(revenue),0) AS s FROM sales')
        : _db.select(
            'SELECT COALESCE(SUM(revenue),0) AS s FROM sales WHERE substr(sale_date,1,7)=?',
            [monthFilter],
          );
    return (rows.first['s'] as num).toDouble();
  }

  List<List<Object?>> exportSalesRows({String? monthFilter}) {
    final rows = monthFilter == null
        ? _db.select(
            'SELECT id, sale_date, sale_type, customer, product, channel, revenue, quantity FROM sales ORDER BY sale_date DESC, id DESC',
          )
        : _db.select(
            'SELECT id, sale_date, sale_type, customer, product, channel, revenue, quantity FROM sales WHERE substr(sale_date,1,7)=? ORDER BY sale_date DESC, id DESC',
            [monthFilter],
          );

    return rows
        .map((r) => [
              r['id'],
              r['sale_date'],
              r['sale_type'],
              r['customer'],
              r['product'],
              r['channel'],
              r['revenue'],
              r['quantity'],
            ])
        .toList();
  }
}
