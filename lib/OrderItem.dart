import 'FoodItem.dart';

class OrderItem {
  final int? orderID;
  final FoodItem item;
  final int count;

  OrderItem({this.orderID, required this.item, required this.count});

  //Used to simply convert the map returned from SQLite into a data object.
  factory OrderItem.fromMap(Map<String, Object?> map) {
    if (!map.containsKey('order_id') || !map.containsKey('order_item_count') || !map.containsKey('food_item_id') || !map.containsKey('food_name') || !map.containsKey('food_price')) {
      throw FormatException("Missing required field. Either IDs, count, or food item values.");
    }

    //Need to check if SQflite returned a integer for our price. Can happen if price is whole.
    final rawPrice = map['food_price'];
    final double parsedPrice = (rawPrice is int) ? rawPrice.toDouble() : rawPrice as double;

    //Create the FoodItem child first.
    final foodItem = FoodItem(
      id: map['food_item_id'] as int,
      name: map['food_name'] as String,
      price: parsedPrice
    );

    return OrderItem(
        orderID: map['order_id'] as int,
        item: foodItem,
        count: map['order_item_count'] as int
    );
  }

  //Used to turn a data object into a map to pass into SQLite.
  Map<String, Object> toMap() {
    final map = {
      'item_id': item.id!, //The food item constructed and put into this order WILL have an ID.
      'count': count
    };

    if (orderID != null) {
      map['order_id'] = orderID!; //Technically, whenever inserting, updating, or etc, OrderID needs to be valid since.
    }

    return map;
  }
}