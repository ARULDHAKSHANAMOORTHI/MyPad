import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/expense_provider.dart';
import '../providers/dashboard_provider.dart';
import '../models/expense.dart';
import 'edit_expense_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final provider = context.read<ExpenseProvider>();
    provider.fetchExpenseDates(_focusedDay.year, _focusedDay.month);
    if (_selectedDay != null) {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDay!);
      provider.fetchExpensesByDate(dateStr);
    }
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
    final dateStr = DateFormat('yyyy-MM-dd').format(selectedDay);
    context.read<ExpenseProvider>().fetchExpensesByDate(dateStr);
  }

  void _onPageChanged(DateTime focusedDay) {
    _focusedDay = focusedDay;
    context.read<ExpenseProvider>().fetchExpenseDates(focusedDay.year, focusedDay.month);
  }

  bool _hasExpense(DateTime day) {
    final dates = context.read<ExpenseProvider>().expenseDates;
    return dates.any((d) => isSameDay(d, day));
  }

  void _editExpense(Expense expense) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditExpenseScreen(
          expense: expense,
          date: _selectedDay != null
              ? DateFormat('yyyy-MM-dd').format(_selectedDay!)
              : DateFormat('yyyy-MM-dd').format(DateTime.now()),
        ),
      ),
    );
    if (result == true) {
      _loadData();
      context.read<DashboardProvider>().fetchDashboard();
    }
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        centerTitle: true,
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime(2020),
                lastDay: DateTime(2030),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: _onDaySelected,
                onPageChanged: _onPageChanged,
                onFormatChanged: (format) {
                  setState(() => _calendarFormat = format);
                },
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                    if (_hasExpense(date)) {
                      return Positioned(
                        bottom: 1,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                ),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonShowsNext: false,
                ),
              ),
              const Divider(),
              // Expense details for selected day
              if (_selectedDay != null) ...[
                if (provider.loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  )
                else if (provider.dateExpenseData != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('dd MMMM yyyy').format(_selectedDay!),
                          style: theme.textTheme.titleMedium,
                        ),
                        Chip(
                          label: Text(
                            'Total: ${_formatCurrency(provider.dateExpenseData!.totalExpense)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          backgroundColor: theme.colorScheme.primaryContainer,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: provider.dateExpenseData!.expenses.isEmpty
                        ? Center(
                            child: Text('No expenses for this day',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant)),
                          )
                        : ListView.builder(
                            itemCount: provider.dateExpenseData!.expenses.length,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemBuilder: (context, index) {
                              final expense = provider.dateExpenseData!.expenses[index];
                              return Card(
                                child: ListTile(
                                  title: Text(expense.description),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _formatCurrency(expense.amount),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 20),
                                        onPressed: () => _editExpense(expense),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ] else
                  const Expanded(
                    child: Center(child: Text('Select a date to view expenses')),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
