import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/bank_account_provider.dart';
import '../models/transaction.dart';
import '../utils/format_utils.dart';

/// Transactions Screen
/// 
/// Displays all transactions with filtering and search capabilities
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<TransactionProvider, BankAccountProvider>(
        builder: (context, transactionProvider, accountProvider, child) {
          return Column(
            children: [
              // Search and Filter Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search transactions...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  transactionProvider.setSearchQuery('');
                                },
                                icon: const Icon(Icons.clear),
                              )
                            : null,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        transactionProvider.setSearchQuery(value);
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: transactionProvider.filterByTransactionType == null,
                            onSelected: (selected) {
                              if (selected) {
                                transactionProvider.setTransactionTypeFilter(null);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Income'),
                            selected: transactionProvider.filterByTransactionType?.name == 'income',
                            onSelected: (selected) {
                              if (selected) {
                                transactionProvider.setTransactionTypeFilter(TransactionType.income);
                              } else {
                                transactionProvider.setTransactionTypeFilter(null);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Expense'),
                            selected: transactionProvider.filterByTransactionType?.name == 'expense',
                            onSelected: (selected) {
                              if (selected) {
                                transactionProvider.setTransactionTypeFilter(TransactionType.expense);
                              } else {
                                transactionProvider.setTransactionTypeFilter(null);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: const Text('Date Range'),
                            avatar: const Icon(Icons.date_range, size: 16),
                            onPressed: () {
                              // Show date range picker
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Transaction List
              Expanded(
                child: transactionProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : transactionProvider.transactions.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'No transactions found',
                                  style: TextStyle(fontSize: 18, color: Colors.grey),
                                ),
                                Text(
                                  'Add your first transaction to get started',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: transactionProvider.transactions.length,
                            itemBuilder: (context, index) {
                              final transaction = transactionProvider.transactions[index];
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: transaction.isIncome
                                        ? Theme.of(context).colorScheme.primaryContainer
                                        : Theme.of(context).colorScheme.errorContainer,
                                    child: Icon(
                                      transaction.isIncome 
                                          ? Icons.arrow_downward 
                                          : Icons.arrow_upward,
                                      color: transaction.isIncome
                                          ? Theme.of(context).colorScheme.onPrimaryContainer
                                          : Theme.of(context).colorScheme.onErrorContainer,
                                    ),
                                  ),
                                  title: Text(
                                    transaction.description,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${transaction.category.name} • ${transaction.paymentPlatform.displayName}',
                                      ),
                                      Text(
                                        FormatUtils.formatDate(transaction.date),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        FormatUtils.formatCurrency(transaction.amount),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: transaction.isIncome ? Colors.green : Colors.red,
                                          fontSize: 16,
                                        ),
                                      ),
                                      if (transaction.recipientOrPayer != null)
                                        Text(
                                          transaction.recipientOrPayer!,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                          ),
                                        ),
                                    ],
                                  ),
                                  onTap: () {
                                    _showTransactionDetails(context, transaction, transactionProvider);
                                  },
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showTransactionDetails(BuildContext context, Transaction transaction, TransactionProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transaction Details',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showEditTransactionDialog(context, transaction, provider);
                      },
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showDeleteTransactionDialog(context, transaction, provider);
                      },
                      icon: const Icon(Icons.delete, color: Colors.red),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Transaction Info
            _buildDetailRow('Amount', FormatUtils.formatTransactionAmount(transaction)),
            _buildDetailRow('Type', transaction.type.displayName),
            _buildDetailRow('Category', transaction.category.name),
            _buildDetailRow('Description', transaction.description),
            _buildDetailRow('Date', FormatUtils.formatDate(transaction.date, includeTime: true)),
            _buildDetailRow('Payment Platform', transaction.paymentPlatform.displayName),
            if (transaction.recipientOrPayer != null)
              _buildDetailRow('Recipient/Payer', transaction.recipientOrPayer!),
            if (transaction.notes != null && transaction.notes!.isNotEmpty)
              _buildDetailRow('Notes', transaction.notes!),
            if (transaction.tags != null && transaction.tags!.isNotEmpty)
              _buildDetailRow('Tags', transaction.tags!),
            if (transaction.referenceNumber != null)
              _buildDetailRow('Reference', transaction.referenceNumber!),
            _buildDetailRow('Recurring', transaction.isRecurring ? 'Yes' : 'No'),
            _buildDetailRow('Created', FormatUtils.formatDate(transaction.createdAt, includeTime: true)),
            
            // Safe area padding
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditTransactionDialog(BuildContext context, Transaction transaction, TransactionProvider provider) {
    // For now, show a placeholder
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Transaction'),
        content: const Text('Edit transaction functionality coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showDeleteTransactionDialog(BuildContext context, Transaction transaction, TransactionProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              final success = await provider.deleteTransaction(transaction.id);
              
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Transaction deleted successfully' : 'Failed to delete transaction',
                    ),
                    backgroundColor: success
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.error,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}