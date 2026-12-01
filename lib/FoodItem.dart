class FoodItem {
  final int? id;
  final String name;
  final double price;

  FoodItem({this.id, required this.name, required this.price});

  //Used to simply convert the map returned from SQLite into a data object.
  factory FoodItem.fromMap(Map<String, Object?> map) {
    if (!map.containsKey('name') || !map.containsKey('price') || !map.containsKey('id')) {
      throw FormatException("Missing required field. Either name, price, or id");
    }

    //Need to check if SQflite returned a integer for our price. Can happen if price is whole.
    final rawPrice = map['price'];
    final double parsedPrice = (rawPrice is int) ? rawPrice.toDouble() : rawPrice as double;

    return FoodItem(
        id: map['id'] as int,
        name: map['name'] as String,
        price: parsedPrice
    );
  }

  //Used to turn a data object into a map to pass into SQLite.
  Map<String, Object> toMap() {
    final map = {
      'name': name,
      'price': price
    };

    if (id != null) {
      map['id'] = id!;
    }

    return map;
  }
}