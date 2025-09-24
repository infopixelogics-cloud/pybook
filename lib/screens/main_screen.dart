import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bank_account_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/account_type.dart';
import '../utils/format_utils.dart';
import 'dashboard_screen.dart';
import 'transactions_screen.dart';
import 'add_transaction_screen.dart';
import 'accounts_screen.dart';
import 'analytics_screen.dart';
import 'sms_monitoring_screen.dart';
import 'export_reports_screen.dart';

/// Main Screen with Bottom Navigation
/// 
/// Primary navigation hub for the PyBook app
/// Includes dashboard, transactions, add transaction, accounts, and analytics
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  // Navigation screens
  final List<Widget> _screens = [
    const DashboardScreen(),
    const TransactionsScreen(), 
    const AddTransactionScreen(),
    const AccountsScreen(),
    const AnalyticsScreen(),
  ];

  // Navigation items
  final List<BottomNavigationBarItem> _navItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.dashboard),
      label: 'Dashboard',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.receipt_long),
      label: 'Transactions',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.add_circle),
      label: 'Add',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.account_balance),
      label: 'Accounts',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.analytics),
      label: 'Analytics',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    // Initialize data loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Initialize app data
  void _initializeData() async {
    try {
      final accountProvider = Provider.of<BankAccountProvider>(context, listen: false);
      final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
      
      // Load existing accounts and transactions
      await accountProvider.initialize();
      await transactionProvider.initialize();
      
      // Create default accounts if none exist
      if (accountProvider.accounts.isEmpty) {
        await _createDefaultAccounts(accountProvider);
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackbar('Failed to initialize app data: $e');
      }
    }
  }

  /// Create default bank accounts for first time users
  Future<void> _createDefaultAccounts(BankAccountProvider provider) async {
    try {
      // Create default personal account
      await provider.createAccount(
        name: 'Personal Account',
        accountType: AccountType.personal,
        initialBalance: 0.0,
        bankName: 'Default Bank',
        description: 'Default personal banking account',
      );

      // Create default company account
      await provider.createAccount(
        name: 'Pydart Inteli Corp Account',
        accountType: AccountType.company,
        initialBalance: 0.0,
        bankName: 'Corporate Bank',
        description: 'Pydart Inteli Corp business account',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Default accounts created successfully'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackbar('Failed to create default accounts: $e');
      }
    }
  }

  /// Show error message
  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  /// Handle navigation item tap
  void _onNavItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  /// Handle page view change
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      body: Consumer2<BankAccountProvider, TransactionProvider>(
        builder: (context, accountProvider, transactionProvider, child) {
          // Show loading indicator while initializing
          if (accountProvider.isLoading && transactionProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading PyBook...'),
                ],
              ),
            );
          }

          // Show error if both providers have errors
          if (accountProvider.error != null && transactionProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load data',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    accountProvider.error ?? 'Unknown error',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _initializeData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: _screens,
          );
        },
      ),
      
      // Bottom Navigation Bar with Material Design 3 style
      bottomNavigationBar: Consumer<BankAccountProvider>(
        builder: (context, accountProvider, child) {
          return Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onNavItemTapped,
              elevation: 0,
              backgroundColor: colorScheme.surface,
              indicatorColor: colorScheme.primaryContainer,
              destinations: _navItems.map((item) {
                return NavigationDestination(
                  icon: item.icon,
                  label: item.label!,
                );
              }).toList(),
            ),
          );
        },
      ),
      
      // Floating Action Button for quick add transaction
      floatingActionButton: _currentIndex != 2 // Don't show on Add Transaction screen
          ? FloatingActionButton(
              onPressed: () => _onNavItemTapped(2), // Navigate to Add Transaction
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              child: const Icon(Icons.add),
            )
          : null,
      
      // App Bar with account switcher and total balance
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(140),
        child: Consumer<BankAccountProvider>(
          builder: (context, accountProvider, child) {
            final currentAccount = accountProvider.currentAccount;
            final totalBalance = accountProvider.totalBalance;
            
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary,
                    colorScheme.primary.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // App Title and Menu
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: colorScheme.surface,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    color: Colors.black,
                                    padding: const EdgeInsets.all(4),
                                    child: Image.asset(
                                      'assets/pybook-w.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'PyBook',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => _showAppMenu(),
                            icon: Icon(
                              Icons.menu,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Current Account and Total Balance
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Current Account Selector
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _showAccountSwitcher(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.onPrimary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      currentAccount?.accountType == AccountType.company
                                          ? Icons.business
                                          : Icons.person,
                                      size: 16,
                                      color: colorScheme.onPrimary,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        currentAccount?.name ?? 'Select Account',
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onPrimary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down,
                                      size: 16,
                                      color: colorScheme.onPrimary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 16),
                          
                          // Total Balance
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Total Balance',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onPrimary.withOpacity(0.8),
                                ),
                              ),
                              Text(
                                FormatUtils.formatCurrency(totalBalance),
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Show account switcher dialog
  void _showAccountSwitcher() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const AccountSwitcherSheet(),
    );
  }

  /// Show app menu
  void _showAppMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const AppMenuSheet(),
    );
  }
}

/// Account Switcher Bottom Sheet
class AccountSwitcherSheet extends StatelessWidget {
  const AccountSwitcherSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BankAccountProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sheet Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Switch Account',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Account List
              ...provider.accounts.map((account) {
                final isSelected = provider.currentAccount?.id == account.id;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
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
                    title: Text(
                      account.name,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                    subtitle: Text(
                      '${account.bankName} • ${FormatUtils.formatCurrency(account.balance)}',
                    ),
                    trailing: isSelected 
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      provider.setCurrentAccount(account);
                      Navigator.pop(context);
                    },
                  ),
                );
              }),
              
              const SizedBox(height: 16),
              
              // Add Account Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    // Navigate to accounts tab (index 3)
                    final mainScreenState = context.findAncestorStateOfType<_MainScreenState>();
                    mainScreenState?._onNavItemTapped(3);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add New Account'),
                ),
              ),
              
              // Safe area padding
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }
}

/// App Menu Bottom Sheet
class AppMenuSheet extends StatelessWidget {
  const AppMenuSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sheet Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menu',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Menu Items
          ListTile(
            leading: const Icon(Icons.sms),
            title: const Text('SMS Monitoring'),
            subtitle: const Text('Auto-detect transactions from SMS'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SmsMonitoringScreen()),
              );
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              // Navigate to settings
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.picture_as_pdf),
            title: const Text('Export Reports'),
            subtitle: const Text('Generate PDF reports for transactions'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ExportReportsScreen()),
              );
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context);
              // Help functionality
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context);
            },
          ),
          
          // Safe area padding
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'PyBook',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 Pydart Inteli Corp Pvt Ltd',
      applicationIcon: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 64,
            height: 64,
            color: Colors.black,
            padding: const EdgeInsets.all(8),
            child: Image.asset(
              'assets/pybook-w.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
      children: [
        const SizedBox(height: 16),
        const Text(
          'Smart expense tracking for personal and corporate use. '
          'Built with Flutter and Material Design 3.',
        ),
      ],
    );
  }
}