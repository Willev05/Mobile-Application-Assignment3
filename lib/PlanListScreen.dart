import 'OrderPlanDAO.dart';
import 'package:flutter/material.dart';
import 'OrderPlan.dart';
import 'PlanEditorScreen.dart';

class PlanListScreen extends StatefulWidget {
  const PlanListScreen({super.key});

  @override
  State<PlanListScreen> createState() => _PlanListScreenState();
}

class _PlanListScreenState extends State<PlanListScreen> {
  late Future<List<OrderPlan>> _plansFuture;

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
        title: const Text("Osmow's Order Planner")
      ),
      body: FutureBuilder<List<OrderPlan>>(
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

          final plans = snapshot.data ?? [];

          if (plans.isEmpty) {
            return const Center(
              child: Text(
                'No meal plans saved yet.\nTap + to create your first plan!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final plan = plans[index];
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