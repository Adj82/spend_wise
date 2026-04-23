import 'package:flutter/material.dart';
import 'package:spend_wise/models/expense.dart';
import 'package:spend_wise/widgets/expense_card.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({
    super.key,
    required this.expenses,
    required this.onAddExpense,
  });

  final List<Expense> expenses;
  final ValueChanged<Expense> onAddExpense;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  ExpenseCategory _selectedCategory = ExpenseCategory.food;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitExpense() {
    final String title = _titleController.text.trim();
    final double? amount = double.tryParse(_amountController.text.trim());

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid title and amount greater than 0.'),
        ),
      );
      return;
    }

    widget.onAddExpense(
      Expense(title: title, amount: amount, category: _selectedCategory),
    );

    _titleController.clear();
    _amountController.clear();
    setState(() {
      _selectedCategory = ExpenseCategory.food;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double total = widget.expenses.fold<double>(
      0,
      (double sum, Expense item) => sum + item.amount,
    );

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Expense title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<ExpenseCategory>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: ExpenseCategory.values
                            .map(
                              (ExpenseCategory category) =>
                                  DropdownMenuItem<ExpenseCategory>(
                                    value: category,
                                    child: Text(category.label),
                                  ),
                            )
                            .toList(),
                        onChanged: (ExpenseCategory? value) {
                          if (value == null) {
                            return;
                          }
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submitExpense,
                    child: const Text('Add expense'),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total spent',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: widget.expenses.isEmpty
              ? const Center(
                  child: Text('No expenses yet. Add your first one above.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: widget.expenses.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Expense expense = widget.expenses[index];
                    return ExpenseCard(expense: expense);
                  },
                ),
        ),
      ],
    );
  }
}
