import 'package:sqflite/sqflite.dart';
import 'DBHelper.dart';
import 'FoodItem.dart';

class FoodItemDAO {
  static final FoodItemDAO instance = FoodItemDAO._internal();

  FoodItemDAO._internal();

  Future<Database> get _db async => await DBHelper.instance.database;

  Future<List<FoodItem>> getAllFoodItems() async {
    final db = await _db;
    final List<FoodItem> foodItems = [];
    final rows = await db.query('food_items');
    for (var row in rows) {
      foodItems.add(FoodItem.fromMap(row));
    }
    return foodItems;
  }

  Future<FoodItem?> getFoodItemByID(int id) async {
    final db = await _db;
    final rows = await db.query('food_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1
    );
    if (rows.isEmpty) return null;
    return FoodItem.fromMap(rows[0]);
  }

  Future<int> insertFoodItem(FoodItem item) async {
    final db = await _db;
    return await db.insert('food_items', item.toMap());
  }
  
  Future<int> updateFoodItem(FoodItem item) async {
    final db = await _db;
    if (item.id == null) {
      throw ArgumentError('Cannot update an item that has not been saved to the database yet.');
    }

    return await db.update('food_items', item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id]
    );
  }

  //This will return either numbers of rows affected, or -1 if Foreign key constraint.
  Future<int> deleteFoodItem(FoodItem item) async {
    final db = await _db;
    if (item.id == null) {
      throw ArgumentError('Cannot delete an item that has not been saved to the database yet.');
    }

    int returnVal = 0;

    try {
      returnVal = await db.delete('food_items',
          where: 'id = ?',
          whereArgs: [item.id]
      );
    }
    catch (e) {
      returnVal = -1;
    }

    return returnVal;
  }
}