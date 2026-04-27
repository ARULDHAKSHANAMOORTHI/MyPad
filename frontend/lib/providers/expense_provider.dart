import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _service = ExpenseService();
  DateExpenseData? _dateExpenseData;
  List<DateTime> _expenseDates = [];
  bool _loading = false;
  String? _error;

  DateExpenseData? get dateExpenseData => _dateExpenseData;
  List<DateTime> get expenseDates => _expenseDates;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchExpensesByDate(String date) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _dateExpenseData = await _service.getExpensesByDate(date);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchExpenseDates(int year, int month) async {
    try {
      _expenseDates = await _service.getExpenseDates(year, month);
    } catch (_) {}
    notifyListeners();
  }

  Future<bool> createExpense(Expense expense) async {
    try {
      await _service.createExpense(expense);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateExpense(int id, Expense expense) async {
    try {
      await _service.updateExpense(id, expense);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteExpense(int id) async {
    try {
      await _service.deleteExpense(id);
      return true;
    } catch (_) {
      return false;
    }
  }
}
