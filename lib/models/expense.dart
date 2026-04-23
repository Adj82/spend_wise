enum ExpenseCategory { food, transport, fun }

class Expense {
  Expense({required this.title, required this.amount, required this.category});

  final String title;
  final double amount;
  final ExpenseCategory category;
}

extension ExpenseCategoryLabel on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.fun:
        return 'Fun';
    }
  }
}
