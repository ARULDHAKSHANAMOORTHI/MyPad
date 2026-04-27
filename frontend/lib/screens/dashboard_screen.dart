import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchDashboard();
    });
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
        title: const Text('MyPad'),
        centerTitle: true,
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null && provider.data == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off, size: 64, color: theme.colorScheme.error),
                  const SizedBox(height: 16),
                  Text('Unable to connect to server',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    onPressed: () => provider.fetchDashboard(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final data = provider.data;
          if (data == null) {
            return const Center(child: Text('No data'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchDashboard(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Balance Card (only if available)
                if (data.balanceAvailable)
                  Card(
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text('Balance',
                              style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer)),
                          const SizedBox(height: 8),
                          Text(
                            _formatCurrency(data.balance ?? 0),
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (data.balanceAvailable) const SizedBox(height: 16),

                // Expense Summary Cards
                _buildExpenseCard(
                  context,
                  'Today\'s Expense',
                  _formatCurrency(data.todayExpense),
                  Icons.today,
                  theme.colorScheme.tertiary,
                ),
                const SizedBox(height: 12),
                _buildExpenseCard(
                  context,
                  'This Week',
                  _formatCurrency(data.weeklyExpense),
                  Icons.date_range,
                  theme.colorScheme.secondary,
                ),
                const SizedBox(height: 12),
                _buildExpenseCard(
                  context,
                  'This Month',
                  _formatCurrency(data.monthlyExpense),
                  Icons.calendar_month,
                  theme.colorScheme.primary,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpenseCard(
      BuildContext context, String title, String amount, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: theme.textTheme.bodyMedium),
        trailing: Text(
          amount,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
