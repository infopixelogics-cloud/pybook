import '../models/bank_account.dart';
import '../models/account_type.dart';
import 'database_service.dart';

/// Bank Account Service
/// 
/// Manages all bank account operations including CRUD operations,
/// balance management, and account switching functionality
class BankAccountService {
  static BankAccountService? _instance;
  static BankAccountService get instance => _instance ??= BankAccountService._();
  
  BankAccountService._();

  final DatabaseService _db = DatabaseService.instance;

  /// Get all bank accounts
  List<BankAccount> getAllAccounts() {
    return _db.bankAccountsBox.values.toList();
  }

  /// Get accounts by type (Personal or Company)
  List<BankAccount> getAccountsByType(AccountType accountType) {
    return _db.bankAccountsBox.values
        .where((account) => account.accountType == accountType)
        .toList();
  }

  /// Get account by ID
  BankAccount? getAccountById(String accountId) {
    return _db.bankAccountsBox.get(accountId);
  }

  /// Create a new bank account
  Future<BankAccount> createAccount({
    required String name,
    required double initialBalance,
    required AccountType accountType,
    required String bankName,
    String? description,
  }) async {
    final account = BankAccount(
      id: 'account_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      balance: initialBalance,
      accountType: accountType,
      bankName: bankName,
      description: description,
    );

    await _db.bankAccountsBox.put(account.id, account);
    print('Account created: ${account.name} with balance: ₹${account.balance}');
    return account;
  }

  /// Update an existing account
  Future<BankAccount> updateAccount(
    String accountId, {
    String? name,
    String? bankName,
    String? description,
  }) async {
    final account = getAccountById(accountId);
    if (account == null) {
      throw Exception('Account not found with ID: $accountId');
    }

    final updatedAccount = account.copyWith(
      name: name,
      bankName: bankName,
      description: description,
      updatedAt: DateTime.now(),
    );

    await _db.bankAccountsBox.put(accountId, updatedAccount);
    print('Account updated: ${updatedAccount.name}');
    return updatedAccount;
  }

  /// Delete an account
  Future<void> deleteAccount(String accountId) async {
    final account = getAccountById(accountId);
    if (account == null) {
      throw Exception('Account not found with ID: $accountId');
    }

    // Check if there are any transactions associated with this account
    final hasTransactions = _db.transactionsBox.values
        .any((transaction) => transaction.bankAccountId == accountId);

    if (hasTransactions) {
      throw Exception('Cannot delete account with existing transactions. Please delete or transfer transactions first.');
    }

    await _db.bankAccountsBox.delete(accountId);
    print('Account deleted: ${account.name}');
  }

  /// Update account balance
  Future<BankAccount> updateBalance(String accountId, double newBalance) async {
    final account = getAccountById(accountId);
    if (account == null) {
      throw Exception('Account not found with ID: $accountId');
    }

    account.setBalance(newBalance);
    await _db.bankAccountsBox.put(accountId, account);
    print('Balance updated for ${account.name}: ₹$newBalance');
    return account;
  }

  /// Add amount to account balance
  Future<BankAccount> addToBalance(String accountId, double amount) async {
    final account = getAccountById(accountId);
    if (account == null) {
      throw Exception('Account not found with ID: $accountId');
    }

    account.updateBalance(amount);
    await _db.bankAccountsBox.put(accountId, account);
    print('Added ₹$amount to ${account.name}. New balance: ₹${account.balance}');
    return account;
  }

  /// Subtract amount from account balance
  Future<BankAccount> subtractFromBalance(String accountId, double amount) async {
    final account = getAccountById(accountId);
    if (account == null) {
      throw Exception('Account not found with ID: $accountId');
    }

    if (!account.hasSufficientBalance(amount)) {
      throw Exception('Insufficient balance. Current balance: ₹${account.balance}, Requested: ₹$amount');
    }

    account.updateBalance(-amount);
    await _db.bankAccountsBox.put(accountId, account);
    print('Subtracted ₹$amount from ${account.name}. New balance: ₹${account.balance}');
    return account;
  }

  /// Get total balance for an account type
  double getTotalBalanceByType(AccountType accountType) {
    return getAccountsByType(accountType)
        .fold(0.0, (total, account) => total + account.balance);
  }

  /// Get total balance across all accounts
  double getTotalBalance() {
    return getAllAccounts()
        .fold(0.0, (total, account) => total + account.balance);
  }

  /// Get default account for an account type
  BankAccount? getDefaultAccount(AccountType accountType) {
    final accounts = getAccountsByType(accountType);
    if (accounts.isEmpty) return null;
    
    // Return the first account or look for one marked as default
    return accounts.first;
  }

  /// Transfer money between accounts
  Future<void> transferBetweenAccounts({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? description,
  }) async {
    final fromAccount = getAccountById(fromAccountId);
    final toAccount = getAccountById(toAccountId);

    if (fromAccount == null) {
      throw Exception('Source account not found');
    }
    if (toAccount == null) {
      throw Exception('Destination account not found');
    }

    if (!fromAccount.hasSufficientBalance(amount)) {
      throw Exception('Insufficient balance in source account');
    }

    // Update balances
    fromAccount.updateBalance(-amount);
    toAccount.updateBalance(amount);

    // Save changes
    await _db.bankAccountsBox.put(fromAccountId, fromAccount);
    await _db.bankAccountsBox.put(toAccountId, toAccount);

    print('Transferred ₹$amount from ${fromAccount.name} to ${toAccount.name}');
  }

  /// Get account statistics
  Map<String, dynamic> getAccountStats() {
    final allAccounts = getAllAccounts();
    final personalAccounts = getAccountsByType(AccountType.personal);
    final companyAccounts = getAccountsByType(AccountType.company);

    return {
      'totalAccounts': allAccounts.length,
      'personalAccounts': personalAccounts.length,
      'companyAccounts': companyAccounts.length,
      'totalBalance': getTotalBalance(),
      'personalBalance': getTotalBalanceByType(AccountType.personal),
      'companyBalance': getTotalBalanceByType(AccountType.company),
      'accountsWithPositiveBalance': allAccounts.where((account) => account.balance > 0).length,
      'accountsWithNegativeBalance': allAccounts.where((account) => account.balance < 0).length,
    };
  }

  /// Search accounts by name
  List<BankAccount> searchAccounts(String query) {
    final searchTerm = query.toLowerCase();
    return getAllAccounts()
        .where((account) => 
            account.name.toLowerCase().contains(searchTerm) ||
            account.bankName.toLowerCase().contains(searchTerm) ||
            (account.description?.toLowerCase().contains(searchTerm) ?? false))
        .toList();
  }

  /// Validate account data before creation/update
  String? validateAccountData({
    required String name,
    required String bankName,
    double? balance,
  }) {
    if (name.trim().isEmpty) {
      return 'Account name cannot be empty';
    }
    if (name.trim().length < 3) {
      return 'Account name must be at least 3 characters long';
    }
    if (bankName.trim().isEmpty) {
      return 'Bank name cannot be empty';
    }
    if (balance != null && balance < 0) {
      return 'Initial balance cannot be negative';
    }
    
    // Check for duplicate names within the same account type
    // This would need account type parameter to implement properly
    
    return null; // Valid
  }
}