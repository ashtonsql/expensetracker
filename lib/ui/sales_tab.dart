import 'package:flutter/material.dart';
import '../data/sale_model.dart';
import 'pressable.dart';

class SalesTab extends StatefulWidget {
  final List<Sale> sales;
  final Future<void> Function(Sale s) onAddSale;
  final Future<void> Function(int id) onDeleteSale;

  const SalesTab({
    super.key,
    required this.sales,
    required this.onAddSale,
    required this.onDeleteSale,
  });

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  final _customerCtrl = TextEditingController();
  final _productCtrl = TextEditingController();
  final _revenueCtrl = TextEditingController();

  int _qty = 1;
  DateTime _date = DateTime.now();

  String _channel = 'Etsy';
  String _saleType = 'Course';

  @override
  void dispose() {
    _customerCtrl.dispose();
    _productCtrl.dispose();
    _revenueCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialDate: _date,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _add() async {
    final customer = _customerCtrl.text.trim();
    final product = _productCtrl.text.trim();
    final revenue = double.tryParse(_revenueCtrl.text.trim());

    if (customer.isEmpty || product.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter customer and product.')),
      );
      return;
    }
    if (revenue == null || revenue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revenue must be a positive number.')),
      );
      return;
    }

    await widget.onAddSale(
      Sale(
        date: _date,
        saleType: _saleType,
        customer: customer,
        product: product,
        channel: _channel,
        revenue: revenue,
        quantity: _qty,
      ),
    );

    setState(() {
      _date = DateTime.now();
      _qty = 1;
      _channel = 'Etsy';
      _saleType = 'Course';
      _customerCtrl.clear();
      _productCtrl.clear();
      _revenueCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Card(
          elevation: 0,
          color: cs.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event),
                  label: Text(_fmt(_date)),
                ),
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String>(
                    value: _channel,
                    items: const [
                      DropdownMenuItem(value: 'Etsy', child: Text('Etsy')),
                      DropdownMenuItem(value: 'Selly', child: Text('Selly')),
                      DropdownMenuItem(value: 'Shopify', child: Text('Shopify')),
                    ],
                    onChanged: (v) => setState(() => _channel = v ?? 'Etsy'),
                    decoration: const InputDecoration(
                      labelText: 'Channel',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String>(
                    value: _saleType,
                    items: const [
                      DropdownMenuItem(value: 'Course', child: Text('Course')),
                      DropdownMenuItem(value: 'Physical', child: Text('Physical')),
                      DropdownMenuItem(value: 'File', child: Text('File')),
                    ],
                    onChanged: (v) => setState(() => _saleType = v ?? 'Course'),
                    decoration: const InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _customerCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Customer',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _productCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Product',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: _revenueCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Revenue',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder()),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text('$_qty'),
                        IconButton(
                          onPressed: () => setState(() => _qty++),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                ),
                PressableButton(
                  onPressed: _add,
                  child: const FilledButton(
                    onPressed: null,
                    child: Text('Add Sale'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Card(
            elevation: 0,
            color: cs.surfaceContainerHighest,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Channel')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Product')),
                  DataColumn(label: Text('Revenue')),
                  DataColumn(label: Text('Qty')),
                  DataColumn(label: Text('')),
                ],
                rows: widget.sales.map((s) {
                  return DataRow(cells: [
                    DataCell(Text(_fmt(s.date))),
                    DataCell(Text(s.channel)),
                    DataCell(Text(s.saleType)),
                    DataCell(Text(s.customer)),
                    DataCell(Text(s.product)),
                    DataCell(Text('\$${s.revenue.toStringAsFixed(2)}')),
                    DataCell(Text('${s.quantity}')),
                    DataCell(
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: s.id == null ? null : () => widget.onDeleteSale(s.id!),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
