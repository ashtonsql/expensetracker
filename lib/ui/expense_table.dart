import 'package:flutter/material.dart';
import '../data/expense_model.dart';

class ExpenseTableCard extends StatelessWidget {
  final List<Expense> expenses;
  final Future<void> Function(int id) onDelete;

  const ExpenseTableCard({
    super.key,
    required this.expenses,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Expenses', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (expenses.isEmpty)
              Text('No expenses yet.', style: TextStyle(color: cs.onSurfaceVariant))
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Category')),
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Store')),
                    DataColumn(label: Text('Amount')),
                    DataColumn(label: Text('')),
                  ],
                  rows: expenses.map((e) {
                    return DataRow(
                      cells: [
                        DataCell(Text(e.yyyyMmDd)),
                        DataCell(Text(e.category)),
                        DataCell(Text(e.name)),
                        DataCell(Text(e.store)),
                        DataCell(Text('\$${e.amount.toStringAsFixed(2)}')),
                        DataCell(
                          IconButton(
                            tooltip: 'Delete',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: e.id == null ? null : () => onDelete(e.id!),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
