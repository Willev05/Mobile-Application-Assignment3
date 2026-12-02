import 'package:assignment3/FoodItem.dart';
import 'package:flutter/material.dart';
import 'OrderPlan.dart';
import 'OrderItem.dart';
import 'FoodItemDAO.dart';
import 'OrderPlanDAO.dart';

class PlanEditorScreen extends StatefulWidget {
  final OrderPlan? existingPlan;

  const PlanEditorScreen({super.key, this.existingPlan});

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  late String _selectedDate;
  final Map<int, int> _selectedItems = {};
  bool _isLoadingMenu = true;
  Map<int, FoodItem> _menuItems = {};
  List<FoodItem> _menuItemList = [];
  late TextEditingController _budgetController;

  double get _currentBudget => double.tryParse(_budgetController.text) ?? 0.0;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.existingPlan?.date ?? "";

    final initialBudget = widget.existingPlan?.budgetLimit ?? 25.00;
    _budgetController = TextEditingController(
      text: initialBudget.toStringAsFixed(2)
    );

    //If editing an existing plan, populate items
    if (widget.existingPlan != null) {
      for (var orderItem in widget.existingPlan!.items) {
        _selectedItems[orderItem.item.id!] = orderItem.count;
      }
    }

    _loadMenu();
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _loadMenu() async {
    final items = await FoodItemDAO.instance.getAllFoodItems();
    final Map<int, FoodItem> itemsMap = {};
    for (var item in items) {
      itemsMap[item.id!] = item;
    }
    setState(() {
      _menuItems = itemsMap;
      _menuItemList = items;
      _isLoadingMenu = false;
    });
  }

  double get _calculatedTotal {
    double total = 0.0;
    for (var itemEntry in _selectedItems.entries) {
      total += _menuItems[itemEntry.key]!.price * itemEntry.value;
    }
    return total;
  }

  void _updateQty(FoodItem item, int delta) {
    setState(() {
      final current = _selectedItems[item.id!] ?? 0;
      final next = current + delta;
      if (next <= 0) {
        _selectedItems.remove(item.id!);
      } else {
        _selectedItems[item.id!] = next;
      }
    });
  }

  Future<void> _savePlan() async {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one item to the plan.')),
      );
      return;
    }

    if (_selectedDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a date before saving.')),
      );
      return;
    }
    final List<OrderItem> orderItems = [];
    for (var itemEntry in _selectedItems.entries) {
      orderItems.add(OrderItem(
      orderID: widget.existingPlan?.id,
      item: _menuItems[itemEntry.key]!,
      count: itemEntry.value
      ));
    }

    final plan = OrderPlan(
      id: widget.existingPlan?.id,
      budgetLimit: _currentBudget,
      date: _selectedDate,
      items: orderItems,
    );

    if (widget.existingPlan == null) {
      await OrderPlanDAO.instance.insertOrder(plan);
    } else {
      await OrderPlanDAO.instance.updateOrder(plan);
    }

    if (!mounted) return;
    Navigator.pop(context, true); //Return true to trigger list refresh
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingPlan == null ? 'Create Meal Plan' : 'Edit Meal Plan'),
      ),
      body: _isLoadingMenu
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          //Date picker header tile
          ListTile(
            title: Text('Plan Date: $_selectedDate'),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: (_selectedDate.isNotEmpty) ? DateTime.parse(_selectedDate) : DateTime.now(),
                firstDate: DateTime(2025),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setState(() => _selectedDate = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}');
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _budgetController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Plan Budget (\$)',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text('Select Menu Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          //Menu items list with quantity controls
          Expanded(
            child: ListView.builder(
              itemCount: _menuItemList.length,
              itemBuilder: (context, index) {
                final item = _menuItemList[index];
                final qty = _selectedItems[item.id] ?? 0;

                return ListTile(
                  title: Text(item.name),
                  subtitle: Text('\$${item.price.toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (qty > 0) ...[
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => _updateQty(item, -1),
                        ),
                        Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Colors.orange),
                        onPressed: () => _updateQty(item, 1),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          //Footer bar with live total calculation and save button
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total: \$${_calculatedTotal.toStringAsFixed(2)} / \$${_currentBudget.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _calculatedTotal <= _currentBudget
                          ? 'Remaining: \$${(_currentBudget - _calculatedTotal).toStringAsFixed(2)}'
                          : 'Over budget by \$${(_calculatedTotal - _currentBudget).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _calculatedTotal <= _currentBudget ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: _savePlan,
                  child: const Text('Save Plan', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}