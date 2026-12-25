import 'package:flutter_test/flutter_test.dart';
import 'package:spend_wise/models/expense.dart';
import 'package:spend_wise/models/todo.dart';
import 'package:spend_wise/utils/money.dart';

void main() {
  test('an expense is the same after saving and loading', () {
    final Expense before = Expense(
      title: 'Metro card',
      amount: 99.5,
      category: ExpenseCategory.transport,
      date: DateTime(2026, 5, 6, 10, 30),
    );
    final Expense after = Expense.fromJson(before.toJson());

    expect(after.title, before.title);
    expect(after.amount, before.amount);
    expect(after.category, before.category);
    expect(after.date, before.date);
  });

  test('an unknown category becomes food', () {
    final Expense expense = Expense.fromJson(<String, dynamic>{
      'title': 'Old entry',
      'amount': '40',
      'category': 'travel',
      'date': '2026-05-06T00:00:00.000',
    });

    expect(expense.category, ExpenseCategory.food);
    expect(expense.amount, 40);
  });

  test('a task is the same after saving and loading', () {
    final Todo before = Todo(
      title: 'Pay the phone bill',
      isDone: true,
      createdAt: DateTime(2026, 5, 6),
    );
    final Todo after = Todo.fromJson(before.toJson());

    expect(after.title, before.title);
    expect(after.isDone, isTrue);
    expect(after.createdAt, before.createdAt);
  });

  test('rupees use two decimals and Indian commas', () {
    expect(formatRupees(240), '₹240.00');
    expect(formatRupees(125000.5), '₹1,25,000.50');
  });
}
