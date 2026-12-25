import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spend_wise/models/expense.dart';
import 'package:spend_wise/models/todo.dart';
import 'package:spend_wise/screens/dashboard_screen.dart';
import 'package:spend_wise/screens/expense_screen.dart';
import 'package:spend_wise/screens/todo_screen.dart';
import 'package:spend_wise/widgets/logo_backdrop.dart';

void main() {
  runApp(const SpendWiseApp());
}

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpendWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Modern Indigo
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: AppBarTheme(
          centerTitle: false,
          backgroundColor: const Color(0xFFF8FAFC),
          titleTextStyle: GoogleFonts.poppins(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      home: const SpendWiseHome(),
    );
  }
}

class SpendWiseHome extends StatefulWidget {
  const SpendWiseHome({super.key});

  @override
  State<SpendWiseHome> createState() => _SpendWiseHomeState();
}

class _SpendWiseHomeState extends State<SpendWiseHome> {
  static const String _expensesKey = 'spendwise_expenses';
  static const String _todosKey = 'spendwise_todos';
  int _selectedTab = 0;
  bool _isLoading = true;

  final List<Expense> _expenses = <Expense>[];
  final List<Todo> _todos = <Todo>[];

  // ── ACTION METHODS ───────────

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final List<String> savedExpenses =
        prefs.getStringList(_expensesKey) ?? <String>[];
    final List<String> savedTodos =
        prefs.getStringList(_todosKey) ?? <String>[];

    if (!mounted) return;

    setState(() {
      _expenses
        ..clear()
        ..addAll(_decodeAll(savedExpenses, Expense.fromJson));
      _todos
        ..clear()
        ..addAll(_decodeAll(savedTodos, Todo.fromJson));
      _sortExpenses();
      _sortTodos();
      _isLoading = false;
    });
  }

  /// Turns saved text back into objects. One damaged entry is skipped, so it
  /// can never stop the rest from loading.
  List<T> _decodeAll<T>(
    List<String> saved,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final List<T> items = <T>[];
    for (final String text in saved) {
      try {
        items.add(fromJson(jsonDecode(text) as Map<String, dynamic>));
      } catch (error) {
        debugPrint('Skipped a saved entry that could not be read: $error');
      }
    }
    return items;
  }

  /// Newest expense first.
  void _sortExpenses() {
    _expenses.sort((Expense a, Expense b) => b.date.compareTo(a.date));
  }

  /// Open tasks first, then finished ones. Newest first in both groups.
  void _sortTodos() {
    _todos.sort((Todo a, Todo b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  Future<void> _saveData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final List<String> expenseJson = _expenses
        .map((Expense item) => jsonEncode(item.toJson()))
        .toList();

    final List<String> todoJson = _todos
        .map((Todo item) => jsonEncode(item.toJson()))
        .toList();

    await prefs.setStringList(_expensesKey, expenseJson);
    await prefs.setStringList(_todosKey, todoJson);
  }

  void _openDashboard() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DashboardScreen(expenses: _expenses, todos: _todos),
      ),
    );
  }

  void _addExpense(Expense expense) {
    setState(() {
      _expenses.add(expense);
      _sortExpenses();
    });
    _saveData();
  }

  void _deleteExpense(int index) {
    setState(() {
      _expenses.removeAt(index);
    });
    _saveData();
  }

  void _addTodo(String title) {
    setState(() {
      _todos.add(Todo(title: title, createdAt: DateTime.now()));
      _sortTodos();
    });
    _saveData();
  }

  void _deleteTodo(int index) {
    setState(() {
      _todos.removeAt(index);
    });
    _saveData();
  }

  void _toggleTodo(int index) {
    setState(() {
      _todos[index].isDone = !_todos[index].isDone;
      _sortTodos();
    });
    _saveData();
  }

  // ── BUILD ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final List<String> titles = <String>['Expenses', 'To-do list'];

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(titles[_selectedTab]),
          actions: [
            IconButton(
              onPressed: _openDashboard,
              icon: const Icon(Icons.dashboard_outlined),
              tooltip: 'Open dashboard',
            ),
          ],
        ),
        body: LogoBackdrop(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _selectedTab == 0
              ? ExpenseScreen(
                  expenses: _expenses,
                  onAddExpense: _addExpense,
                  onDeleteExpense: _deleteExpense,
                )
              : TodoScreen(
                  todos: _todos,
                  onAddTodo: _addTodo,
                  onToggleTodo: _toggleTodo,
                  onDeleteTodo: _deleteTodo,
                ),
        ),

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (int index) {
            setState(() {
              _selectedTab = index;
            });
          },

          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: 'Expenses',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.checklist_outlined),
              label: 'To-do',
            ),
          ],
        ),
      ),
    );
  }
}
