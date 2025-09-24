import 'package:flutter/foundation.dart';
import '../models/bank_account.dart';
import '../models/account_type.dart';
import '../services/bank_account_service.dart';

/// Bank Account Provider
/// 
/// Manages bank account state and operations using Provider pattern
/// Handles account switching, balance updates, and CRUD operations
class BankAccountProvider extends ChangeNotifier {
  final BankAccountService _accountService = BankAccountService.instance;
  
  // Current state
  List<BankAccount> _accounts = [];
  BankAccount? _selectedAccount;
  AccountType _selectedAccountType = AccountType.personal;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<BankAccount> get accounts => _accounts;
  BankAccount? get selectedAccount => _selectedAccount;
  AccountType get selectedAccountType => _selectedAccountType;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get accounts by currently selected type
  List<BankAccount> get accountsByType => 
      _accounts.where((account) => account.accountType == _selectedAccountType).toList();

  /// Get total balance for currently selected account type
  double get totalBalanceByType => 
      accountsByType.fold(0.0, (total, account) => total + account.balance);

  /// Get total balance across all accounts
  double get totalBalance => 
      _accounts.fold(0.0, (total, account) => total + account.balance);

  /// Initialize the provider by loading accounts
  Future<void> initialize() async {
    await loadAccounts();
    _selectDefaultAccount();
  }

  /// Load all accounts from the service
  Future<void> loadAccounts() async {
    try {
      _setLoading(true);
      _clearError();
      
      _accounts = _accountService.getAllAccounts();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load accounts: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Switch between Personal and Company account types
  void switchAccountType(AccountType accountType) {
    if (_selectedAccountType != accountType) {
      _selectedAccountType = accountType;
      _selectDefaultAccount();
      notifyListeners();
    }
  }

  /// Select a specific account
  void selectAccount(BankAccount account) {
    if (_selectedAccount?.id != account.id) {
      _selectedAccount = account;
      _selectedAccountType = account.accountType;
      notifyListeners();
    }
  }

  /// Create a new bank account
  Future<BankAccount?> createAccount({
    required String name,
    required double initialBalance,
    required AccountType accountType,
    required String bankName,
    String? description,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      // Validate input
      final validationError = _accountService.validateAccountData(
        name: name,
        bankName: bankName,
        balance: initialBalance,
      );
      
      if (validationError != null) {
        _setError(validationError);
        return null;
      }

      final account = await _accountService.createAccount(
        name: name,
        initialBalance: initialBalance,
        accountType: accountType,
        bankName: bankName,
        description: description,
      );

      await loadAccounts();
      selectAccount(account);
      
      return account;
    } catch (e) {
      _setError('Failed to create account: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing account
  Future<bool> updateAccount(
    String accountId, {
    String? name,
    String? bankName,
    String? description,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      // Validate input if name or bank name is being updated
      if (name != null || bankName != null) {
        final validationError = _accountService.validateAccountData(
          name: name ?? _selectedAccount!.name,
          bankName: bankName ?? _selectedAccount!.bankName,
        );
        
        if (validationError != null) {
          _setError(validationError);
          return false;
        }
      }

      await _accountService.updateAccount(
        accountId,
        name: name,
        bankName: bankName,
        description: description,
      );

      await loadAccounts();
      
      // Update selected account if it was the one being updated
      if (_selectedAccount?.id == accountId) {
        _selectedAccount = _accounts.firstWhere((account) => account.id == accountId);
      }
      
      return true;
    } catch (e) {
      _setError('Failed to update account: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete an account
  Future<bool> deleteAccount(String accountId) async {
    try {
      _setLoading(true);
      _clearError();

      await _accountService.deleteAccount(accountId);
      await loadAccounts();
      
      // If the deleted account was selected, select a new default
      if (_selectedAccount?.id == accountId) {
        _selectDefaultAccount();
      }
      
      return true;
    } catch (e) {
      _setError('Failed to delete account: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update account balance
  Future<bool> updateAccountBalance(String accountId, double newBalance) async {
    try {
      _setLoading(true);
      _clearError();

      await _accountService.updateBalance(accountId, newBalance);
      await loadAccounts();
      
      // Update selected account if it was the one being updated
      if (_selectedAccount?.id == accountId) {
        _selectedAccount = _accounts.firstWhere((account) => account.id == accountId);
      }
      
      return true;
    } catch (e) {
      _setError('Failed to update balance: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Transfer money between accounts
  Future<bool> transferBetweenAccounts({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? description,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      await _accountService.transferBetweenAccounts(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        description: description,
      );

      await loadAccounts();
      return true;
    } catch (e) {
      _setError('Transfer failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get account by ID
  BankAccount? getAccountById(String accountId) {
    try {
      return _accounts.firstWhere((account) => account.id == accountId);
    } catch (e) {
      return null;
    }
  }

  /// Search accounts by name
  List<BankAccount> searchAccounts(String query) {
    if (query.isEmpty) return accountsByType;
    
    return _accountService.searchAccounts(query)
        .where((account) => account.accountType == _selectedAccountType)
        .toList();
  }

  /// Get account statistics
  Map<String, dynamic> getAccountStats() {
    return _accountService.getAccountStats();
  }

  /// Get current selected account (alias for selectedAccount)
  BankAccount? get currentAccount => _selectedAccount;

  /// Set current account
  void setCurrentAccount(BankAccount account) {
    _selectedAccount = account;
    _selectedAccountType = account.accountType;
    notifyListeners();
  }

  /// Select default account for current account type
  void _selectDefaultAccount() {
    final typeAccounts = accountsByType;
    if (typeAccounts.isNotEmpty) {
      _selectedAccount = typeAccounts.first;
    } else {
      _selectedAccount = null;
    }
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String errorMessage) {
    _error = errorMessage;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  /// Clear all errors and states (useful for testing or reset)
  void reset() {
    _accounts = [];
    _selectedAccount = null;
    _selectedAccountType = AccountType.personal;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}