import 'OrderPlanDAO.dart';
import 'package:flutter/material.dart';
import 'OrderPlan.dart';
import 'PlanEditorScreen.dart';
import 'FoodItemManagerScreen.dart';

class PlanListScreen extends StatefulWidget {
  const PlanListScreen({super.key});

  @override
  State<PlanListScreen> createState() => _PlanListScreenState();
}

class _PlanListScreenState extends State<PlanListScreen> {
  late Future<List<OrderPlan>> _plansFuture;
  final _searchController = TextEditingController();
  List<OrderPlan> _cachedAllPlans = [];

  @override
  void initState() {
    super.initState();
    _refreshPlans();
  }

  void _refreshPlans() {
    setState(() {
      _plansFuture = OrderPlanDAO.instance.getAllOrderPlans();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Osmow's Order Planner"),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.restaurant_menu),
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                tooltip: 'Manage Menu Items',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FoodItemManagerScreen()),
                  );
                },
              ),
            ),
          ),
        ]
      ),
      body: Column(
        children: [
          //Search / Date Query Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search date (YYYY-MM-DD)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.clear),
                )
                    : null,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) => setState(() {}),
            ),
          ),
          Expanded(
            child:
            FutureBuilder<List<OrderPlan>>(
              future: _plansFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading plans: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                _cachedAllPlans = snapshot.data ?? [];

                final query = _searchController.text.trim();
                final plansToDisplay = query.isEmpty
                    ? _cachedAllPlans
                    : _cachedAllPlans.where((p) => p.date.contains(query)).toList();

                if (_cachedAllPlans.isEmpty || plansToDisplay.isEmpty) {
                  return const Center(
                    child: Text(
                      'No meal plans saved yet.\nTap + to create your first plan!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: plansToDisplay.length,
                  itemBuilder: (context, index) {
                    final plan = plansToDisplay[index];
                    final dateStr = plan.date;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(
                          'Plan #${plan.id ?? 'New'}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Created: $dateStr\nItem count: ${plan.getTotalItemCount()}'),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await OrderPlanDAO.instance.deleteOrder(plan);
                            _refreshPlans();
                          },
                        ),
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlanEditorScreen(existingPlan: plan),
                            ),
                          );
                          if (result == true) {
                            _refreshPlans();
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          )
        ]
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PlanEditorScreen(),
            ),
          );
          if (result == true) _refreshPlans();
        },
      ),
    );
  }
}