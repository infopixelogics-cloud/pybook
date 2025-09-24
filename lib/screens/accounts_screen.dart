import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bank_account_provider.dart';
import '../models/account_type.dart';
import '../utils/format_utils.dart';

/// Accounts Screen
/// 
/// Manage bank accounts - view, add, edit, delete accounts
/// Switch between personal and company accounts
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<BankAccountProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              // Account Type Tabs
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<AccountType>(
                        segments: const [
                          ButtonSegment<AccountType>(
                            value: AccountType.personal,
                            label: Text('Personal'),
                            icon: Icon(Icons.person),
                          ),
                          ButtonSegment<AccountType>(
                            value: AccountType.company,
                            label: Text('Company'),
                            icon: Icon(Icons.business),
                          ),
                        ],
                        selected: {provider.selectedAccountType},
                        onSelectionChanged: (Set<AccountType> selection) {
                          provider.switchAccountType(selection.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Accounts List
              Expanded(
                child: provider.accountsByType.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance,
                              size: 64,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No ${provider.selectedAccountType.name} accounts',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add your first ${provider.selectedAccountType.name} account to get started',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () {
                                _showAddAccountDialog(context, provider);
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Add Account'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: provider.accountsByType.length,
                        itemBuilder: (context, index) {
                          final account = provider.accountsByType[index];
                          final isSelected = provider.currentAccount?.id == account.id;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            elevation: isSelected ? 4 : 1,
                            color: isSelected
                                ? Theme.of(context).colorScheme.primaryContainer
                                : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.surfaceVariant,
                                child: Icon(
                                  account.accountType == AccountType.company
                                      ? Icons.business
                                      : Icons.person,
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      account.name,
                                      style: TextStyle(
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'Active',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Theme.of(context).colorScheme.onPrimary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(account.bankName),
                                  const SizedBox(height: 4),
                                  Text(
                                    FormatUtils.formatCurrency(account.balance),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: account.balance >= 0
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  switch (value) {
                                    case 'select':
                                      provider.setCurrentAccount(account);
                                      break;
                                    case 'edit':
                                      // Navigate to edit account
                                      break;
                                    case 'delete':
                                      _showDeleteConfirmation(context, provider, account.id);
                                      break;
                                  }
                                },
                                itemBuilder: (BuildContext context) => [
                                  if (!isSelected)
                                    const PopupMenuItem<String>(
                                      value: 'select',
                                      child: Row(
                                        children: [
                                          Icon(Icons.check_circle),
                                          SizedBox(width: 8),
                                          Text('Select'),
                                        ],
                                      ),
                                    ),
                                  const PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit),
                                        SizedBox(width: 8),
                                        Text('Edit'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Delete', style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                if (!isSelected) {
                                  provider.setCurrentAccount(account);
                                }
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
      floatingActionButton: Consumer<BankAccountProvider>(
        builder: (context, provider, child) {
          return FloatingActionButton(
            onPressed: () {
              _showAddAccountDialog(context, provider);
            },
            child: const Icon(Icons.add),
          );
        },
      ),
    );
  }

  void _showAddAccountDialog(BuildContext context, BankAccountProvider provider) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final bankNameController = TextEditingController();
    final balanceController = TextEditingController(text: '0.00');
    final descriptionController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add ${provider.selectedAccountType.displayName} Account'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Account Name',
                    hintText: 'e.g., Primary Savings',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Account name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: bankNameController,
                  decoration: const InputDecoration(
                    labelText: 'Bank Name',
                    hintText: 'e.g., State Bank of India',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Bank name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: balanceController,
                  decoration: const InputDecoration(
                    labelText: 'Initial Balance',
                    prefixText: '₹ ',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Initial balance is required';
                    }
                    final balance = double.tryParse(value);
                    if (balance == null) {
                      return 'Enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Additional notes about this account',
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
              if (formKey.currentState!.validate()) {
                final name = nameController.text.trim();
                final bankName = bankNameController.text.trim();
                final balance = double.parse(balanceController.text.trim());
                final description = descriptionController.text.trim().isEmpty 
                    ? null : descriptionController.text.trim();
                
                Navigator.of(context).pop();
                
                final account = await provider.createAccount(
                  name: name,
                  initialBalance: balance,
                  accountType: provider.selectedAccountType,
                  bankName: bankName,
                  description: description,
                );
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        account != null 
                            ? 'Account created successfully' 
                            : 'Failed to create account',
                      ),
                      backgroundColor: account != null
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Create Account'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, BankAccountProvider provider, String accountId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete this account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await provider.deleteAccount(accountId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Account deleted successfully' : 'Failed to delete account',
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