import 'package:flutter/material.dart';

class SummaryTab extends StatelessWidget {
  final String? monthFilter;
  final Future<void> Function(String? ym) onSetMonth;
  final double totalRevenue;
  final double totalExpenses;

  const SummaryTab({
    super.key,
    required this.monthFilter,
    required this.onSetMonth,
    required this.totalRevenue,
    required this.totalExpenses,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final profit = totalRevenue - totalExpenses;

    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Revenue − Expenses',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(monthFilter == null ? 'All time' : 'Filtered: $monthFilter', style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: 16),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _bigTile(context, 'Revenue', totalRevenue),
                _bigTile(context, 'Expenses', totalExpenses),
                _bigTile(context, 'Profit', profit),
              ],
            ),

            const SizedBox(height: 18),
            Text('Filter by month (YYYY-MM):', style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),

            Row(
              children: [
                SizedBox(
                  width: 220,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: '2026-02',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (v) => onSetMonth(v.trim().isEmpty ? null : v.trim()),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () => onSetMonth(null),
                  child: const Text('Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bigTile(BuildContext context, String label, double value) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: 240,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: cs.onSurfaceVariant)),
          const SizedBox(height: 6),
          Text('\$${value.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
