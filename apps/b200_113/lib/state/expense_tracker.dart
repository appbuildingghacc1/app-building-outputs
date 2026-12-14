import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseTracker extends ChangeNotifier {
  ExpenseTracker() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _filter;
  int _nextId = 0;

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  List<Expense> get visibleExpenses {
    final list = _filter == null
        ? List<Expense>.from(_expenses)
        : _expenses.where((expense) => expense.category == _filter).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
  }) {
    _expenses.add(
      Expense(
        id: 'e${_nextId++}',
        title: title,
        amount: amount,
        category: category,
        date: date ?? DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void restoreExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void clearAll() {
    if (_expenses.isEmpty) {
      return;
    }
    _expenses.clear();
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll(<Expense>[
      Expense(
        id: 'e${_nextId++}',
        title: 'Coffee & pastry',
        amount: 8.75,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'e${_nextId++}',
        title: 'Metro card top-up',
        amount: 30,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'e${_nextId++}',
        title: 'Groceries',
        amount: 64.20,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'e${_nextId++}',
        title: 'Electricity bill',
        amount: 91.40,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'e${_nextId++}',
        title: 'Cinema tickets',
        amount: 24,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
  }
}
