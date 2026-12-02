import 'DBHelper.dart';
import 'package:sqflite/sqflite.dart';
import 'OrderPlan.dart';
import 'OrderItem.dart';

class OrderPlanDAO {
  static final OrderPlanDAO instance = OrderPlanDAO._internal();

  OrderPlanDAO._internal();

  Future<Database> get _db async => await DBHelper.instance.database;

  Future<List<OrderPlan>> getAllOrderPlans() async {
    final db = await _db;
    final List<OrderPlan> foodItems = [];
    final rows = await db.rawQuery('''
      SELECT
        op.id AS order_id,
        op.budget_limit AS budget_limit,
        op.date AS plan_date,
        oi.count AS order_item_count,
        fi.id AS food_item_id,
        fi.name AS food_name,
        fi.price AS food_price
       FROM order_plans op
       JOIN order_items oi ON op.id = oi.order_id
       JOIN food_items fi ON oi.item_id = fi.id
       ORDER BY op.id DESC
    ''');

    if (rows.isEmpty) return [];

    //We need to group the rows by order id, since the join will make many rows relating to the order plan.
    final Map<int, List<Map<String, Object?>>> groupedRows = {};
    for (var row in rows) {
      final orderID = row['order_id'] as int;
      groupedRows.putIfAbsent(orderID, () => []).add(row);
    }

    //Now, transform each order_id row list into a proper order plan object.
    final List<OrderPlan> orderPlans = [];
    for (var entry in groupedRows.entries) {
      final orderID = entry.key;
      final planRows = entry.value;

      //Assemble all the order items.
      final List<OrderItem> items = [];
      for (var row in planRows) {
        items.add(OrderItem.fromMap(row));
      }

      //Now create the actual OrderPlans
      final rawBudgetLimit = planRows[0]['budget_limit'];
      final double parsedBudgetLimit = (rawBudgetLimit is int) ? rawBudgetLimit.toDouble() : rawBudgetLimit as double;
      final date = planRows[0]['plan_date'] as String;

      orderPlans.add(OrderPlan(
        id: orderID,
        budgetLimit: parsedBudgetLimit,
        date: date,
        items: items
      ));
    }

    return orderPlans;
  }

  Future<OrderPlan?> getOrderByID(int orderID) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT
        op.id AS order_id,
        op.budget_limit AS budget_limit,
        op.date AS plan_date,
        oi.count AS order_item_count,
        fi.id AS food_item_id,
        fi.name AS food_name,
        fi.price AS food_price
       FROM order_plans op
       JOIN order_items oi ON op.id = oi.order_id
       JOIN food_items fi ON oi.item_id = fi.id
       ORDER BY op.id DESC
       WHERE op.id = ?
    ''', [orderID]);

    if (rows.isEmpty) return null;

    //Create all the order items linked with this order.
    final List<OrderItem> items = [];
    for (var row in rows) {
      items.add(OrderItem.fromMap(row));
    }

    //Now create the actual OrderPlan
    final rawBudgetLimit = rows[0]['budget_limit'];
    final double parsedBudgetLimit = (rawBudgetLimit is int) ? rawBudgetLimit.toDouble() : rawBudgetLimit as double;
    final date = rows[0]['plan_date'] as String;

    return OrderPlan(
        id: orderID,
        budgetLimit: parsedBudgetLimit,
        date: date,
        items: items
    );
  }

  Future<int> insertOrder(OrderPlan orderPlan) async {
    final db = await _db;
    return await db.transaction((txn) async {
      //We need to grab the generated ID for the order, to insert the order items into its proper table.
      final orderID = await txn.insert('order_plans', orderPlan.toMap());

      //Insert all order items into its table. Assume food items valid and exist already. Manually make the map since we need to specify the order id ourself.
      for (var item in orderPlan.items) {
        await txn.insert('order_items', {
          'order_id': orderID,
          'item_id': item.item.id,
          'count': item.count
        });
      }

      //Return the order id fom the first insert.
      return orderID;
    });
  }

  Future<int> deleteOrder(OrderPlan orderPlan) async {
    final db = await _db;
    if (orderPlan.id == null) {
      throw ArgumentError('Cannot delete an order that has not been saved to the database yet.');
    }

    return await db.delete(
      'order_plans',
      where: 'id = ?',
      whereArgs: [orderPlan.id!]
    );
  }

  Future<int> updateOrder(OrderPlan orderPlan) async {
    final db = await _db;
    if (orderPlan.id == null) {
      throw ArgumentError('Cannot update an order that has not been saved to the database yet.');
    }

    return await db.transaction((txn) async {
      //Easiest way to do this is to update the order plan in its table.
      final changesMade = await txn.update('order_plans',
        orderPlan.toMap(),
        where: 'id = ?',
        whereArgs: [orderPlan.id!]
      );

      //Easiest way for the order items is to delete all rows related to the order plan, and reinsert the new ones.
      await txn.delete('order_items',
        where: 'order_id = ?',
        whereArgs: [orderPlan.id!]
      );

      //Now, reinsert them.
      for (var item in orderPlan.items) {
        await txn.insert('order_items', {
          'order_id': orderPlan.id!,
          'item_id': item.item.id,
          'count': item.count
        });
      }

      return changesMade;
    });
  }
}