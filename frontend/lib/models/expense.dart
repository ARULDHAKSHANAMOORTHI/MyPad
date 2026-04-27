class Expense {
  final int? id;
  final String description;
  final double amount;
  final String? date;

  Expense({this.id, required this.description, required this.amount, this.date});

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      description: json['description'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'amount': amount,
      if (date != null) 'date': date,
    };
  }
}

class DateExpenseData {
  final String date;
  final double totalExpense;
  final List<Expense> expenses;

  DateExpenseData({
    required this.date,
    required this.totalExpense,
    required this.expenses,
  });

  factory DateExpenseData.fromJson(Map<String, dynamic> json) {
    return DateExpenseData(
      date: json['date'] ?? '',
      totalExpense: (json['totalExpense'] ?? 0).toDouble(),
      expenses: (json['expenses'] as List<dynamic>?)
              ?.map((e) => Expense.fromJson(e))
              .toList() ??
          [],
    );
  }
}
