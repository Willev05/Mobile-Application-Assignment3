import 'OrderItem.dart';

class OrderPlan {
  final int? id;
  final String date;
  final double budgetLimit;
  final List<OrderItem> items;

  OrderPlan({this.id, required this.date, required this.budgetLimit, required this.items});

  //This will only work for updating the order plans table, since it ignores the order items.
  Map<String, Object> toMap() {
    final map = {
      'date': date,
      'budget_limit': budgetLimit
    };

    if (id != null) {
      map['id'] = id!;
    }

    return map;
  }

  int getTotalItemCount() {
    int count = 0;
    for (var item in items) {
      count += item.count;
    }
    return count;
  }
}