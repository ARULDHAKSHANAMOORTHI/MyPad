class DashboardData {
  final double todayExpense;
  final double weeklyExpense;
  final double monthlyExpense;
  final bool balanceAvailable;
  final double? balance;

  DashboardData({
    required this.todayExpense,
    required this.weeklyExpense,
    required this.monthlyExpense,
    required this.balanceAvailable,
    this.balance,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      todayExpense: (json['todayExpense'] ?? 0).toDouble(),
      weeklyExpense: (json['weeklyExpense'] ?? 0).toDouble(),
      monthlyExpense: (json['monthlyExpense'] ?? 0).toDouble(),
      balanceAvailable: json['balanceAvailable'] ?? false,
      balance: json['balance'] != null ? (json['balance']).toDouble() : null,
    );
  }
}
