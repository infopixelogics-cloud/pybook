import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/transaction_provider.dart';
import '../providers/bank_account_provider.dart';
import '../utils/format_utils.dart';

/// Analytics Screen
/// 
/// Displays comprehensive analytics, charts, and insights
/// Shows spending trends, category breakdowns, and financial health
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedPeriod = 0; // 0: This Month, 1: Last 3 Months, 2: Last 6 Months, 3: This Year

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<TransactionProvider, BankAccountProvider>(
        builder: (context, transactionProvider, accountProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Period Selector
                _buildPeriodSelector(),
                
                const SizedBox(height: 24),

                // Summary Cards
                _buildSummaryCards(transactionProvider),
                
                const SizedBox(height: 24),

                // Spending Trend Chart
                _buildSpendingTrendSection(transactionProvider),
                
                const SizedBox(height: 24),

                // Category Breakdown
                _buildCategoryBreakdownSection(transactionProvider),
                
                const SizedBox(height: 24),

                // Monthly Comparison
                _buildMonthlyComparisonSection(transactionProvider),
                
                const SizedBox(height: 80), // Bottom padding for FAB
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analytics Period',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ToggleButtons(
                isSelected: List.generate(4, (index) => index == _selectedPeriod),
                onPressed: (index) {
                  setState(() {
                    _selectedPeriod = index;
                  });
                },
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('This Month'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('3 Months'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('6 Months'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('This Year'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(TransactionProvider provider) {
    final income = provider.getMonthlyIncome();
    final expenses = provider.getMonthlyExpenses();
    final netFlow = income - expenses;

    return Row(
      children: [
        Expanded(
          child: Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.trending_up,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Income',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    FormatUtils.formatCurrency(income),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        const SizedBox(width: 8),
        
        Expanded(
          child: Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.trending_down,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Expenses',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    FormatUtils.formatCurrency(expenses),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        const SizedBox(width: 8),
        
        Expanded(
          child: Card(
            color: netFlow >= 0 
                ? Theme.of(context).colorScheme.surfaceVariant
                : Theme.of(context).colorScheme.errorContainer.withOpacity(0.5),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    netFlow >= 0 ? Icons.savings : Icons.warning,
                    color: netFlow >= 0 
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Net Flow',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    FormatUtils.formatCurrency(netFlow),
                    style: TextStyle(
                      color: netFlow >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpendingTrendSection(TransactionProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spending Trend',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _buildSpendingChart(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendingChart() {
    // Placeholder data - should be replaced with real data
    final spots = [
      const FlSpot(1, 1000),
      const FlSpot(2, 1500),
      const FlSpot(3, 800),
      const FlSpot(4, 1200),
      const FlSpot(5, 2000),
      const FlSpot(6, 1800),
      const FlSpot(7, 1600),
    ];

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownSection(TransactionProvider provider) {
    final categoryExpenses = provider.getCategoryExpenses();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Category Breakdown',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            
            if (categoryExpenses.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(Icons.pie_chart, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        'No expense data available',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...categoryExpenses.entries.take(5).map((entry) {
                final total = categoryExpenses.values.fold(0.0, (a, b) => a + b);
                final percentage = (entry.value / total * 100);
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key.name),
                          Text(
                            FormatUtils.formatCurrency(entry.value),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${percentage.toStringAsFixed(1)}% of total expenses',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              
            if (categoryExpenses.length > 5)
              TextButton(
                onPressed: () {
                  // Show all categories
                },
                child: const Text('View All Categories'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyComparisonSection(TransactionProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Comparison',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            
            // Placeholder for monthly comparison chart
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'Monthly Comparison Chart',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'Coming Soon...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}