import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/bank_account_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/account_type.dart';
import '../utils/format_utils.dart';

/// Dashboard Screen
/// 
/// Main overview screen showing account balances, recent transactions,
/// spending insights, and quick action buttons
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      body: Consumer2<BankAccountProvider, TransactionProvider>(
        builder: (context, accountProvider, transactionProvider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await accountProvider.loadAccounts();
              await transactionProvider.loadTransactions();
            },
            child: CustomScrollView(
              slivers: [
                // Quick Stats Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildQuickStatsCards(context, accountProvider, transactionProvider),
                  ),
                ),

                // Recent Transactions Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Recent Transactions',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            TextButton(
                              onPressed: () {
                                // Navigate to transactions screen
                              },
                              child: const Text('View All'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),

                // Recent Transactions List
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final recentTransactions = transactionProvider.recentTransactions.take(5).toList();
                      
                      if (recentTransactions.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'No transactions yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  'Add your first transaction to get started',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      
                      if (index >= recentTransactions.length) return null;
                      
                      final transaction = recentTransactions[index];
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: transaction.isIncome
                                  ? colorScheme.primaryContainer
                                  : colorScheme.errorContainer,
                              child: Icon(
                                transaction.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                                color: transaction.isIncome
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onErrorContainer,
                              ),
                            ),
                            title: Text(transaction.description),
                            subtitle: Text(
                              '${transaction.category.name} • ${FormatUtils.formatDate(transaction.date)}',
                            ),
                            trailing: Text(
                              FormatUtils.formatCurrency(transaction.amount),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: transaction.isIncome ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: transactionProvider.recentTransactions.isEmpty ? 1 : 
                               transactionProvider.recentTransactions.take(5).length,
                  ),
                ),

                // Spending Insights Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Spending Insights',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        _buildSpendingChart(context, transactionProvider),
                      ],
                    ),
                  ),
                ),

                // Quick Actions Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Actions',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        _buildQuickActions(context),
                      ],
                    ),
                  ),
                ),

                // Add some bottom padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickStatsCards(BuildContext context, BankAccountProvider accountProvider, TransactionProvider transactionProvider) {
    final currentAccount = accountProvider.currentAccount;
    final monthlyIncome = transactionProvider.getMonthlyIncome();
    final monthlyExpense = transactionProvider.getMonthlyExpenses();

    return Column(
      children: [
        // Current Account Balance Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current Balance',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Icon(
                      currentAccount?.accountType == AccountType.company
                          ? Icons.business
                          : Icons.person,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  FormatUtils.formatCurrency(currentAccount?.balance ?? 0.0),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                if (currentAccount != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${currentAccount.name} • ${currentAccount.bankName}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Monthly Income vs Expense Cards
        Row(
          children: [
            // Monthly Income
            Expanded(
              child: Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.trending_up,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'This Month',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Income',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        FormatUtils.formatCurrency(monthlyIncome),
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

            // Monthly Expense
            Expanded(
              child: Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.trending_down,
                            color: Theme.of(context).colorScheme.onErrorContainer,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'This Month',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Expenses',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        FormatUtils.formatCurrency(monthlyExpense),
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
          ],
        ),
      ],
    );
  }

  Widget _buildSpendingChart(BuildContext context, TransactionProvider transactionProvider) {
    final categoryExpenses = transactionProvider.getCategoryExpenses();
    
    if (categoryExpenses.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.pie_chart, size: 48, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No expense data available',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final total = categoryExpenses.values.fold(0.0, (a, b) => a + b);
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: categoryExpenses.entries.map((entry) {
                    final index = categoryExpenses.keys.toList().indexOf(entry.key);
                    final percentage = (entry.value / total * 100);
                    
                    return PieChartSectionData(
                      value: entry.value,
                      color: colors[index % colors.length],
                      title: '${percentage.toStringAsFixed(1)}%',
                      radius: 80,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: categoryExpenses.entries.map((entry) {
                final index = categoryExpenses.keys.toList().indexOf(entry.key);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.key.name,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    // Find the main screen and navigate to add transaction tab
                    final mainScreenContext = context.findAncestorWidgetOfExactType();
                    if (mainScreenContext != null) {
                      // Navigate to add transaction tab (index 2)
                      Navigator.of(context).pop();
                      // This would need to be implemented with proper state management
                      // For now, show a snackbar
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Navigate to Add Income')),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(Icons.add_circle, size: 32, color: Colors.green),
                        SizedBox(height: 8),
                        Text('Add Income', style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    // Show snackbar for add expense action
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Navigate to Add Expense')),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(Icons.remove_circle, size: 32, color: Colors.red),
                        SizedBox(height: 8),
                        Text('Add Expense', style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    // Show transfer dialog or screen
                    _showTransferDialog(context);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(Icons.swap_horiz, size: 32, color: Colors.blue),
                        SizedBox(height: 8),
                        Text('Transfer', style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    // Show budget screen placeholder
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Budget feature coming soon!')),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(Icons.savings, size: 32, color: Colors.purple),
                        SizedBox(height: 8),
                        Text('Budget', style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showTransferDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => Consumer<BankAccountProvider>(
        builder: (context, accountProvider, child) {
          final accounts = accountProvider.accounts;
          String? fromAccountId;
          String? toAccountId;
          
          if (accounts.length < 2) {
            return AlertDialog(
              title: const Text('Transfer Not Available'),
              content: const Text('You need at least 2 accounts to transfer money.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'),
                ),
              ],
            );
          }
          
          return AlertDialog(
            title: const Text('Transfer Money'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatefulBuilder(
                      builder: (context, setState) => Column(
                        children: [
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'From Account'),
                            value: fromAccountId,
                            items: accounts.map((account) => DropdownMenuItem(
                              value: account.id,
                              child: Text('${account.name} (₹${account.balance.toStringAsFixed(2)})'),
                            )).toList(),
                            onChanged: (value) => setState(() => fromAccountId = value),
                            validator: (value) => value == null ? 'Please select source account' : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'To Account'),
                            value: toAccountId,
                            items: accounts.map((account) => DropdownMenuItem(
                              value: account.id,
                              child: Text(account.name),
                            )).toList(),
                            onChanged: (value) => setState(() => toAccountId = value),
                            validator: (value) {
                              if (value == null) return 'Please select destination account';
                              if (value == fromAccountId) return 'Cannot transfer to same account';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: amountController,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixText: '₹ ',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Amount is required';
                        final amount = double.tryParse(value);
                        if (amount == null || amount <= 0) return 'Enter valid amount';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description (Optional)',
                        hintText: 'Transfer description',
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate() && fromAccountId != null && toAccountId != null) {
                    final amount = double.parse(amountController.text.trim());
                    final description = descriptionController.text.trim().isEmpty 
                        ? null : descriptionController.text.trim();
                    
                    Navigator.of(context).pop();
                    
                    final success = await accountProvider.transferBetweenAccounts(
                      fromAccountId: fromAccountId!,
                      toAccountId: toAccountId!,
                      amount: amount,
                      description: description,
                    );
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success ? 'Transfer completed successfully' : 'Transfer failed',
                          ),
                          backgroundColor: success 
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.error,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Transfer'),
              ),
            ],
          );
        },
      ),
    );
  }
}