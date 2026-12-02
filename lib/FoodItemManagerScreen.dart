import 'package:flutter/material.dart';
import 'FoodItem.dart';
import 'FoodItemDAO.dart';

class FoodItemManagerScreen extends StatefulWidget {
  const FoodItemManagerScreen({super.key});

  @override
  State<FoodItemManagerScreen> createState() => _FoodItemManagerScreenState();
}

class _FoodItemManagerScreenState extends State<FoodItemManagerScreen> {
  List<FoodItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await FoodItemDAO.instance.getAllFoodItems();
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  // Show a dialog to Add or Edit a Food Item
  Future<void> _showEditDialog({FoodItem? itemToEdit}) async {
    final nameController = TextEditingController(text: itemToEdit?.name ?? '');
    final priceController = TextEditingController(
      text: itemToEdit != null ? itemToEdit.price.toStringAsFixed(2) : '',
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(itemToEdit == null ? 'Add Food Item' : 'Edit Food Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Price (\$)', prefixText: '\$'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final price = double.tryParse(priceController.text) ?? 0.0;

              if (name.isNotEmpty && price > 0) {
                if (itemToEdit == null) {
                  // Insert new item
                  await FoodItemDAO.instance.insertFoodItem(
                    FoodItem(id: 0, name: name, price: price),
                  );
                } else {
                  // Update existing item
                  await FoodItemDAO.instance.updateFoodItem(
                    FoodItem(id: itemToEdit.id, name: name, price: price),
                  );
                }
                Navigator.pop(context);
                _loadItems(); // Refresh list
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteItem(FoodItem item) async {
    if (await FoodItemDAO.instance.deleteFoodItem(item) < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot delete a food that is part of a plan.')),
      );
      return;
    }
    _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Menu Items')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          return ListTile(
            title: Text(item.name),
            subtitle: Text('\$${item.price.toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditDialog(itemToEdit: item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteItem(item),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}