import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  //We want a singleton.
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  //Protect the constructor by making a custom, private one.
  DBHelper._init();

  //Getter for the database.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('osmows_budgeter.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path,
        version: 1,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    //Create the food items table.
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price DOUBLE NOT NULL 
      )
    ''');

    //Create the order plans table.
    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        budget_limit DOUBLE NOT NULL
      )
    ''');

    //Create the order items table. For the many to many relationship between the other two tables.
    await db.execute('''
      CREATE TABLE order_items (
        order_id INTEGER NOT NULL,
        item_id INTEGER NOT NULL,
        count INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES order_plans(id) ON DELETE CASCADE,
        FOREIGN KEY (item_id) REFERENCES food_items(id) ON DELETE RESTRICT
      )
    ''');

    //Seed database on initial launch.
    await _seedFoodItems(db);
  }

  Future<void> _seedFoodItems(Database db) async {
    final Batch batch = db.batch();

    batch.insert('food_items', {'name': 'Chicken on the stix', 'price': 12.79});
    batch.insert('food_items', {'name': 'Falafel on the stix', 'price': 12.79});
    batch.insert('food_items', {'name': 'Beef on the stix', 'price': 15.29});
    batch.insert('food_items', {'name': 'Lamb on the stix', 'price': 16.29});
    batch.insert('food_items', {'name': 'Chicken on the rocks', 'price': 12.79});
    batch.insert('food_items', {'name': 'Falafel on the rocks', 'price': 12.79});
    batch.insert('food_items', {'name': 'Beef on the rocks', 'price': 15.29});
    batch.insert('food_items', {'name': 'Lamb on the rocks', 'price': 16.29});
    batch.insert('food_items', {'name': 'Chicken half and half', 'price': 13.79});
    batch.insert('food_items', {'name': 'Falafel half and half', 'price': 13.79});
    batch.insert('food_items', {'name': 'Beef half and half', 'price': 16.29});
    batch.insert('food_items', {'name': 'Lamb half and half', 'price': 17.29});
    batch.insert('food_items', {'name': 'Chicken shawarma wrap', 'price': 9.99});
    batch.insert('food_items', {'name': 'Falafel wrap', 'price': 9.99});
    batch.insert('food_items', {'name': 'Beef shawarma wrap', 'price': 11.49});
    batch.insert('food_items', {'name': 'Lamb shawarma wrap', 'price': 12.49});
    batch.insert('food_items', {'name': 'Philly shawarma wrap', 'price': 13.49});
    batch.insert('food_items', {'name': 'Chicken shawarma poutine', 'price': 14.79});
    batch.insert('food_items', {'name': 'Beef shawarma poutine', 'price': 17.29});
    batch.insert('food_items', {'name': 'Lamb shawarma poutine', 'price': 18.29});

    await batch.commit(noResult: true);
  }
}