import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spend_wise/main.dart';
import 'package:spend_wise/models/expense.dart';
import 'package:spend_wise/models/todo.dart';

Future<void> openApp(
  WidgetTester tester, {
  List<String> expenses = const <String>[],
  List<String> todos = const <String>[],
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'spendwise_expenses': expenses,
    'spendwise_todos': todos,
  });
  await tester.pumpWidget(const SpendWiseApp());
  await tester.pumpAndSettle();
}

String expense(String title, double amount, DateTime date) => jsonEncode(
  Expense(
    title: title,
    amount: amount,
    category: ExpenseCategory.food,
    date: date,
  ).toJson(),
);

String task(String title, {bool isDone = false}) => jsonEncode(
  Todo(title: title, isDone: isDone, createdAt: DateTime(2026, 5)).toJson(),
);

void main() {
  // Tests have no internet, so they use the default font.
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('adds an expense, shows the total and saves it', (tester) async {
    await openApp(tester);
    expect(find.textContaining('No expenses yet'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Expense title'),
      'Lunch',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '240');
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();

    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('₹240.00'), findsNWidgets(2));
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('spendwise_expenses'), hasLength(1));
  });

  testWidgets('refuses an empty title or a bad amount', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Add expense'));
    await tester.pump();
    expect(find.textContaining('Enter a valid title'), findsOneWidget);
  });

  testWidgets('closing the date filter without choosing keeps it', (
    tester,
  ) async {
    await openApp(
      tester,
      expenses: <String>[
        expense('Today', 100, DateTime.now()),
        expense('Long ago', 50, DateTime(2026)),
      ],
    );
    final Finder filter = find.byTooltip('Filter by date');
    await tester.tap(filter);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Spent on this day'), findsOneWidget);
    expect(find.text('Long ago'), findsNothing);

    await tester.tap(filter);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Spent on this day'), findsOneWidget);

    await tester.tap(find.text('Clear filter'));
    await tester.pumpAndSettle();
    expect(find.text('Long ago'), findsOneWidget);
  });

  testWidgets('a new task goes above the finished ones', (tester) async {
    await openApp(tester, todos: <String>[task('Finished', isDone: true)]);
    await tester.tap(find.text('To-do'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'New task'), 'New');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('New')).dy,
      lessThan(tester.getTopLeft(find.text('Finished')).dy),
    );
  });

  testWidgets('one damaged entry does not hide the others', (tester) async {
    await openApp(
      tester,
      expenses: <String>[
        'not json',
        jsonEncode(<String, dynamic>{'title': 'Bad date', 'date': 'soon'}),
        expense('Still here', 60, DateTime.now()),
      ],
    );
    expect(find.text('Still here'), findsOneWidget);
  });

  testWidgets('the dashboard adds everything up, even large amounts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openApp(
      tester,
      expenses: <String>[
        expense('House', 987654321000, DateTime(2026)),
        expense('Tea', 20, DateTime.now()),
      ],
      todos: <String>[task('One'), task('Two', isDone: true)],
    );
    await tester.tap(find.byTooltip('Open dashboard'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('₹20.00'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
  });
}
