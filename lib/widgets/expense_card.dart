import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spend_wise/models/expense.dart';
import 'package:spend_wise/utils/money.dart';

class ExpenseCard extends StatelessWidget {
  const ExpenseCard({super.key, required this.expense});
  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(child: Icon(expense.category.icon, size: 20)),
        title: Text(
          expense.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${expense.category.label} • ${DateFormat.yMMMd().format(expense.date)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          formatRupees(expense.amount),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
