import 'package:flutter/material.dart';
import 'package:spend_wise/models/expense.dart';
import 'package:spend_wise/models/todo.dart';
import 'package:spend_wise/widgets/dashboard_metric_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.expenses,
    required this.todos,
  });

  final List<Expense> expenses;
  final List<Todo> todos;

  @override
  Widget build(BuildContext context) {
    final double totalSpent = expenses.fold<double>(
      0,
      (double sum, Expense item) => sum + item.amount,
    );
    final int doneCount = todos.where((Todo item) => item.isDone).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          DashboardMetricCard(
            label: 'Total spent',
            value: '\$${totalSpent.toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet_outlined,
            color: Colors.teal,
          ),
          DashboardMetricCard(
            label: 'Expenses added',
            value: '${expenses.length}',
            icon: Icons.receipt_long_outlined,
            color: Colors.orange,
          ),
          DashboardMetricCard(
            label: 'Tasks done',
            value: '$doneCount / ${todos.length}',
            icon: Icons.check_circle_outline,
            color: Colors.green,
          ),
        ],
      ),
    );
  }
}
