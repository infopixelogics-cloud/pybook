import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../models/transaction_category.dart';
import '../models/account_type.dart';
import '../services/transaction_service.dart';

/// Transaction Provider
/// 
/// Manages transaction state and operations using Provider pattern
/// Handles filtering, searching, and CRUD operations for transactions
class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService.instance;
  
  // Current state
  List<Transaction> _allTransactions = [];
  List<Transaction> _filteredTransactions = [];
  bool _isLoading = false;
  String? _error;
  
  // Filters
  AccountType? _filterByAccountType;
  String? _filterByAccountId;
  TransactionType? _filterByTransactionType;
  String? _filterByCategoryId;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;
  String _searchQuery = '';

  // Getters
  List<Transaction> get transactions => _filteredTransactions;
  List<Transaction> get allTransactions => _allTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  
  // Filter getters
  AccountType? get filterByAccountType => _filterByAccountType;
  String? get filterByAccountId => _filterByAccountId;
  TransactionType? get filterByTransactionType => _filterByTransactionType;
  String? get filterByCategoryId => _filterByCategoryId;
  DateTime? get filterStartDate => _filterStartDate;
  DateTime? get filterEndDate => _filterEndDate;

  /// Initialize the provider by loading transactions
  Future<void> initialize() async {
    await loadTransactions();
  }

  /// Load all transactions from the service
  Future<void> loadTransactions() async {
    try {
      _setLoading(true);
      _clearError();
      
      _allTransactions = _transactionService.getAllTransactions();
      _applyFilters();
    } catch (e) {
      _setError('Failed to load transactions: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Create a new transaction
  Future<Transaction?> createTransaction({
    required double amount,
    required TransactionType type,
    required TransactionCategory category,
    required String description,
    required DateTime date,
    required AccountType accountType,
    required String bankAccountId,
    required PaymentPlatform paymentPlatform,
    String? recipientOrPayer,
    String? notes,
    List<String>? tags,
    bool isRecurring = false,
    String? referenceNumber,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final transaction = await _transactionService.createTransaction(
        amount: amount,
        type: type,
        category: category,
        description: description,
        date: date,
        accountType: accountType,
        bankAccountId: bankAccountId,
        paymentPlatform: paymentPlatform,
        recipientOrPayer: recipientOrPayer,
        notes: notes,
        tags: tags,
        isRecurring: isRecurring,
        referenceNumber: referenceNumber,
      );

      await loadTransactions();
      return transaction;
    } catch (e) {
      _setError('Failed to create transaction: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing transaction
  Future<bool> updateTransaction(
    String transactionId, {
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    String? description,
    DateTime? date,
    String? bankAccountId,
    PaymentPlatform? paymentPlatform,
    String? recipientOrPayer,
    String? notes,
    List<String>? tags,
    bool? isRecurring,
    String? referenceNumber,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      await _transactionService.updateTransaction(
        transactionId,
        amount: amount,
        type: type,
        category: category,
        description: description,
        date: date,
        bankAccountId: bankAccountId,
        paymentPlatform: paymentPlatform,
        recipientOrPayer: recipientOrPayer,
        notes: notes,
        tags: tags,
        isRecurring: isRecurring,
        referenceNumber: referenceNumber,
      );

      await loadTransactions();
      return true;
    } catch (e) {
      _setError('Failed to update transaction: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a transaction
  Future<bool> deleteTransaction(String transactionId) async {
    try {
      _setLoading(true);
      _clearError();

      await _transactionService.deleteTransaction(transactionId);
      await loadTransactions();
      return true;
    } catch (e) {
      _setError('Failed to delete transaction: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Set search query and apply filters
  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      _applyFilters();
    }
  }

  /// Set account type filter
  void setAccountTypeFilter(AccountType? accountType) {
    if (_filterByAccountType != accountType) {
      _filterByAccountType = accountType;
      _applyFilters();
    }
  }

  /// Set account ID filter
  void setAccountIdFilter(String? accountId) {
    if (_filterByAccountId != accountId) {
      _filterByAccountId = accountId;
      _applyFilters();
    }
  }

  /// Set transaction type filter
  void setTransactionTypeFilter(TransactionType? type) {
    if (_filterByTransactionType != type) {
      _filterByTransactionType = type;
      _applyFilters();
    }
  }

  /// Set category ID filter
  void setCategoryIdFilter(String? categoryId) {
    if (_filterByCategoryId != categoryId) {
      _filterByCategoryId = categoryId;
      _applyFilters();
    }
  }

  /// Set date range filter
  void setDateRangeFilter(DateTime? startDate, DateTime? endDate) {
    if (_filterStartDate != startDate || _filterEndDate != endDate) {
      _filterStartDate = startDate;
      _filterEndDate = endDate;
      _applyFilters();
    }
  }

  /// Clear all filters
  void clearAllFilters() {
    _filterByAccountType = null;
    _filterByAccountId = null;
    _filterByTransactionType = null;
    _filterByCategoryId = null;
    _filterStartDate = null;
    _filterEndDate = null;
    _searchQuery = '';
    _applyFilters();
  }

  /// Apply current filters to transactions
  void _applyFilters() {
    var filtered = List<Transaction>.from(_allTransactions);

    // Apply search query filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((transaction) => 
          transaction.matchesSearch(_searchQuery)).toList();
    }

    // Apply account type filter
    if (_filterByAccountType != null) {
      filtered = filtered.where((transaction) => 
          transaction.accountType == _filterByAccountType).toList();
    }

    // Apply account ID filter
    if (_filterByAccountId != null) {
      filtered = filtered.where((transaction) => 
          transaction.bankAccountId == _filterByAccountId).toList();
    }

    // Apply transaction type filter
    if (_filterByTransactionType != null) {
      filtered = filtered.where((transaction) => 
          transaction.type == _filterByTransactionType).toList();
    }

    // Apply category filter
    if (_filterByCategoryId != null) {
      filtered = filtered.where((transaction) => 
          transaction.category.id == _filterByCategoryId).toList();
    }

    // Apply date range filter
    if (_filterStartDate != null && _filterEndDate != null) {
      filtered = filtered.where((transaction) => 
          transaction.date.isAfter(_filterStartDate!.subtract(const Duration(days: 1))) &&
          transaction.date.isBefore(_filterEndDate!.add(const Duration(days: 1)))).toList();
    }

    _filteredTransactions = filtered;
    notifyListeners();
  }

  /// Get transactions for today
  List<Transaction> getTodayTransactions() {
    return _transactionService.getTodayTransactions();
  }

  /// Get transactions for current week
  List<Transaction> getCurrentWeekTransactions() {
    return _transactionService.getCurrentWeekTransactions();
  }

  /// Get transactions for current month
  List<Transaction> getCurrentMonthTransactions() {
    return _transactionService.getCurrentMonthTransactions();
  }

  /// Calculate total income for current filters
  double getTotalIncome() {
    return _filteredTransactions
        .where((transaction) => transaction.type == TransactionType.income)
        .fold(0.0, (total, transaction) => total + transaction.amount);
  }

  /// Calculate total expenses for current filters
  double getTotalExpenses() {
    return _filteredTransactions
        .where((transaction) => transaction.type == TransactionType.expense)
        .fold(0.0, (total, transaction) => total + transaction.amount);
  }

  /// Calculate net amount for current filters
  double getNetAmount() {
    return getTotalIncome() - getTotalExpenses();
  }

  /// Get spending by categories for current filters
  Map<String, double> getSpendingByCategory() {
    final expenses = _filteredTransactions
        .where((transaction) => transaction.type == TransactionType.expense);
    
    final categorySpending = <String, double>{};
    for (final transaction in expenses) {
      final categoryName = transaction.category.name;
      categorySpending[categoryName] = (categorySpending[categoryName] ?? 0) + transaction.amount;
    }
    
    return categorySpending;
  }

  /// Get income by categories for current filters
  Map<String, double> getIncomeByCategory() {
    final incomes = _filteredTransactions
        .where((transaction) => transaction.type == TransactionType.income);
    
    final categoryIncome = <String, double>{};
    for (final transaction in incomes) {
      final categoryName = transaction.category.name;
      categoryIncome[categoryName] = (categoryIncome[categoryName] ?? 0) + transaction.amount;
    }
    
    return categoryIncome;
  }

  /// Get transaction statistics
  Map<String, dynamic> getTransactionStats() {
    final stats = _transactionService.getTransactionStats();
    
    // Add filtered statistics
    stats['filteredTransactions'] = _filteredTransactions.length;
    stats['filteredIncome'] = getTotalIncome();
    stats['filteredExpenses'] = getTotalExpenses();
    stats['filteredNetAmount'] = getNetAmount();
    
    return stats;
  }

  /// Get recent transactions (latest 10)
  List<Transaction> get recentTransactions {
    final sorted = List<Transaction>.from(_allTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(10).toList();
  }

  /// Get monthly income for current month
  double getMonthlyIncome() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    return _allTransactions
        .where((transaction) => 
            transaction.isIncome &&
            transaction.date.isAfter(startOfMonth) &&
            transaction.date.isBefore(endOfMonth.add(const Duration(days: 1))))
        .fold(0.0, (total, transaction) => total + transaction.amount);
  }

  /// Get monthly expenses for current month
  double getMonthlyExpenses() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    return _allTransactions
        .where((transaction) => 
            !transaction.isIncome &&
            transaction.date.isAfter(startOfMonth) &&
            transaction.date.isBefore(endOfMonth.add(const Duration(days: 1))))
        .fold(0.0, (total, transaction) => total + transaction.amount);
  }

  /// Get expenses grouped by category for current month
  Map<TransactionCategory, double> getCategoryExpenses() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final expenses = _allTransactions
        .where((transaction) => 
            !transaction.isIncome &&
            transaction.date.isAfter(startOfMonth) &&
            transaction.date.isBefore(endOfMonth.add(const Duration(days: 1))))
        .toList();

    final Map<TransactionCategory, double> categoryExpenses = {};
    
    for (final transaction in expenses) {
      categoryExpenses[transaction.category] = 
          (categoryExpenses[transaction.category] ?? 0.0) + transaction.amount;
    }

    return categoryExpenses;
  }

  /// Get transaction by ID
  Transaction? getTransactionById(String transactionId) {
    try {
      return _allTransactions.firstWhere((transaction) => transaction.id == transactionId);
    } catch (e) {
      return null;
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

  /// Reset all state (useful for testing or logout)
  void reset() {
    _allTransactions = [];
    _filteredTransactions = [];
    _isLoading = false;
    _error = null;
    _filterByAccountType = null;
    _filterByAccountId = null;
    _filterByTransactionType = null;
    _filterByCategoryId = null;
    _filterStartDate = null;
    _filterEndDate = null;
    _searchQuery = '';
    notifyListeners();
  }
}