import 'package:sqflite/sqflite.dart';
import 'FoodItem.dart';

class FoodItemDAO {
  final Database _db;

  FoodItemDAO(this._db);

  Future<List<FoodItem>> getAllFoodItems() async {
    final List<FoodItem> foodItems = [];
    final rows = await _db.query('food_items');
    for (var row in rows) {
      foodItems.add(FoodItem.fromMap(row));
    }
    return foodItems;
  }

  Future<FoodItem?> getFoodItemByID(int id) async {
    final rows = await _db.query('food_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1
    );
    if (rows.isEmpty) return null;
    return FoodItem.fromMap(rows[0]);
  }

  Future<int> insertFoodItem(FoodItem item) async {
    return await _db.insert('food_items', item.toMap());
  }
  
  Future<int> updateFoodItem(FoodItem item) async {
    if (item.id == null) {
      throw ArgumentError('Cannot update an item that has not been saved to the database yet.');
    }

    return await _db.update('food_items', item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id]
    );
  }

  Future<int> deleteFoodItem(FoodItem item) async {
    if (item.id == null) {
      throw ArgumentError('Cannot delete an item that has not been saved to the database yet.');
    }

    return await _db.delete('food_items',
      where: 'id = ?',
      whereArgs: [item.id]
    );
  }
}