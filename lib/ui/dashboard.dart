import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/expense_model.dart';
import '../data/sale_model.dart';

import 'sidebar.dart';
import 'expense_table.dart';
import 'sales_tab.dart';
import 'summary_tab.dart';
import 'chart.dart';

enum AppTab { expenses, charts, sales, profit }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  AppTab tab = AppTab.expenses;

  String? monthFilter; // YYYY-MM
  bool loading = true;

  List<Expense> expenses = const [];
  Map<String, double> monthlyExpenseTotals = const {};

  List<Sale> sales = const [];

  double totalExpenses = 0;
  double totalRevenue = 0;

  @override
  void initState() {
    super.initState();
    _reloadAll();
  }

  Future<void> _reloadAll() async {
    setState(() => loading = true);

    final db = await AppDb.instance;

    final ex = await db.listExpenses(monthFilter: monthFilter);
    final mt = await db.monthlyExpenseTotalsLast12();
    final sa = await db.listSales(monthFilter: monthFilter);

    final expSum = await db.sumExpenses(monthFilter: monthFilter);
    final revSum = await db.sumRevenue(monthFilter: monthFilter);

    setState(() {
      expenses = ex;
      monthlyExpenseTotals = mt;
      sales = sa;
      totalExpenses = expSum;
      totalRevenue = revSum;
      loading = false;
    });
  }

  Future<void> _addExpenses(List<Expense> items) async {
    final db = await AppDb.instance;
    for (final e in items) {
      await db.insertExpense(e);
    }
    await _reloadAll();
  }

  Future<void> _deleteExpense(int id) async {
    final db = await AppDb.instance;
    await db.deleteExpense(id);
    await _reloadAll();
  }

  Future<void> _addSale(Sale s) async {
    final db = await AppDb.instance;
    await db.insertSale(s);
    await _reloadAll();
  }

  Future<void> _deleteSale(int id) async {
    final db = await AppDb.instance;
    await db.deleteSale(id);
    await _reloadAll();
  }

  Future<void> _exportCsv() async {
    final db = await AppDb.instance;

    final savePath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save CSV report',
      fileName: tab == AppTab.sales ? 'sales_report.csv' : 'expense_report.csv',
      allowedExtensions: ['csv'],
      type: FileType.custom,
    );

    if (savePath == null) return;

    late final List<String> headers;
    late final List<List<Object?>> rows;

    if (tab == AppTab.sales) {
      headers = ['id', 'sale_date', 'sale_type', 'customer', 'product', 'channel', 'revenue', 'quantity'];
      rows = db.exportSalesRows(monthFilter: monthFilter);
    } else {
      headers = ['id', 'spent_date', 'category', 'name', 'store', 'amount', 'receipt_path'];
      rows = db.exportExpensesRows(monthFilter: monthFilter);
    }

    final buffer = StringBuffer();
    buffer.writeln(headers.join(','));
    for (final r in rows) {
      buffer.writeln(r.map(_csvCell).join(','));
    }

    await File(savePath).writeAsString(buffer.toString(), flush: true);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved: $savePath')));
  }

  String _csvCell(Object? v) {
    final s = (v ?? '').toString();
    if (s.contains(',') || s.contains('"') || s.contains('\n')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final title = switch (tab) {
      AppTab.expenses => 'Expenses',
      AppTab.charts => 'Charts',
      AppTab.sales => 'Sales',
      AppTab.profit => 'Profit',
    };

    final main = loading
        ? const Center(child: CircularProgressIndicator())
        : switch (tab) {
            AppTab.expenses => ExpenseTableCard(expenses: expenses, onDelete: _deleteExpense),
            AppTab.charts => ExpenseCharts(monthlyTotals: monthlyExpenseTotals),
            AppTab.sales => SalesTab(sales: sales, onAddSale: _addSale, onDeleteSale: _deleteSale),
            AppTab.profit => SummaryTab(
                monthFilter: monthFilter,
                onSetMonth: (ym) async {
                  setState(() => monthFilter = ym);
                  await _reloadAll();
                },
                totalRevenue: totalRevenue,
                totalExpenses: totalExpenses,
              ),
          };

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (monthFilter != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(child: Text('Filter: $monthFilter')),
            ),
          IconButton(
            tooltip: 'Clear filter',
            onPressed: monthFilter == null
                ? null
                : () async {
                    setState(() => monthFilter = null);
                    await _reloadAll();
                  },
            icon: const Icon(Icons.filter_alt_off),
          ),
          IconButton(
            tooltip: 'Download CSV',
            onPressed: _exportCsv,
            icon: const Icon(Icons.download_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (tab == AppTab.expenses)
            Container(
              width: 360,
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(right: BorderSide(color: cs.outlineVariant.withOpacity(0.6))),
              ),
              child: Sidebar(onAddExpenses: _addExpenses),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: main,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (i) => setState(() => tab = AppTab.values[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Expenses'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Charts'),
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Sales'),
          NavigationDestination(icon: Icon(Icons.calculate), label: 'Profit'),
        ],
      ),
    );
  }
}
