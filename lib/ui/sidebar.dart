import 'package:flutter/material.dart';
import '../data/expense_model.dart';
import 'pressable.dart';

class Sidebar extends StatefulWidget {
  final Future<void> Function(List<Expense> items) onAddExpenses;

  const Sidebar({super.key, required this.onAddExpenses});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  final _nameCtrl = TextEditingController();
  final _storeCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int _qty = 1;

  String _category = 'Material';
  final _categories = const [
    'Material',
    'Tool',
    'Machine',
    'Supplies',
    'Packaging Supplies',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _storeCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialDate: _selectedDate,
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _add() async {
    final name = _nameCtrl.text.trim();
    final store = _storeCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim());

    if (name.isEmpty || store.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Name and Store.')),
      );
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Amount must be a positive number (ex: 4.99).')),
      );
      return;
    }

    final items = List.generate(_qty, (_) {
      return Expense(
        date: _selectedDate,
        category: _category,
        name: name,
        store: store,
        amount: amount,
        receiptPath: null,
      );
    });

    await widget.onAddExpenses(items);

    setState(() {
      _selectedDate = DateTime.now();
      _qty = 1;
      _category = 'Material';
      _nameCtrl.clear();
      _storeCtrl.clear();
      _amountCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Add Expense',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),

          FilledButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event),
            label: Text('Date: ${_fmt(_selectedDate)}'),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _category,
            items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v ?? 'Material'),
            decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Name / Item', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _storeCtrl,
            decoration: const InputDecoration(labelText: 'Store / Vendor', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount (per item)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),

          InputDecorator(
            decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder()),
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
          const SizedBox(height: 12),

          PressableButton(
            onPressed: _add,
            child: const FilledButton(
              onPressed: null,
              child: Text('Add'),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
