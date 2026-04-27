import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/expense.dart';

class ExpenseService {
  Future<Expense> createExpense(Expense expense) async {
    final response = await http.post(
      Uri.parse(ApiConstants.expenses),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(expense.toJson()),
    );
    if (response.statusCode == 200) {
      return Expense.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create expense');
  }

  Future<DateExpenseData> getExpensesByDate(String date) async {
    final response = await http.get(
      Uri.parse('${ApiConstants.expenses}/date?date=$date'),
    );
    if (response.statusCode == 200) {
      return DateExpenseData.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load expenses');
  }

  Future<Expense> updateExpense(int id, Expense expense) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.expenses}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(expense.toJson()),
    );
    if (response.statusCode == 200) {
      return Expense.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update expense');
  }

  Future<void> deleteExpense(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.expenses}/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete expense');
    }
  }

  Future<List<DateTime>> getExpenseDates(int year, int month) async {
    final response = await http.get(
      Uri.parse('${ApiConstants.expenses}/dates?year=$year&month=$month'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> dates = jsonDecode(response.body);
      return dates.map((d) => DateTime.parse(d)).toList();
    }
    throw Exception('Failed to load expense dates');
  }
}
