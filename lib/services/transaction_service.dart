import '../models/transaction.dart';
import '../models/transaction_category.dart';
import '../models/account_type.dart';
import '../services/database_service.dart';
import '../services/bank_account_service.dart';

/// Transaction Service
/// 
/// Manages all transaction operations including CRUD operations,
/// filtering, searching, and analytics functionality
class TransactionService {
  static TransactionService? _instance;
  static TransactionService get instance => _instance ??= TransactionService._();
  
  TransactionService._();

  final DatabaseService _db = DatabaseService.instance;
  final BankAccountService _accountService = BankAccountService.instance;

  /// Get all transactions
  List<Transaction> getAllTransactions() {
    return _db.transactionsBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // Most recent first
  }

  /// Get transactions by account type
  List<Transaction> getTransactionsByAccountType(AccountType accountType) {
    return _db.transactionsBox.values
        .where((transaction) => transaction.accountType == accountType)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get transactions by bank account ID
  List<Transaction> getTransactionsByAccountId(String accountId) {
    return _db.transactionsBox.values
        .where((transaction) => transaction.bankAccountId == accountId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get transactions by type (Income or Expense)
  List<Transaction> getTransactionsByType(TransactionType type) {
    return _db.transactionsBox.values
        .where((transaction) => transaction.type == type)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get transactions by category
  List<Transaction> getTransactionsByCategory(String categoryId) {
    return _db.transactionsBox.values
        .where((transaction) => transaction.category.id == categoryId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get transactions within date range
  List<Transaction> getTransactionsByDateRange(DateTime startDate, DateTime endDate) {
    return _db.transactionsBox.values
        .where((transaction) => 
            transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
            transaction.date.isBefore(endDate.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get transaction by ID
  Transaction? getTransactionById(String transactionId) {
    return _db.transactionsBox.get(transactionId);
  }

  /// Create a new transaction
  Future<Transaction> createTransaction({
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
    // Validate the bank account exists
    final account = _accountService.getAccountById(bankAccountId);
    if (account == null) {
      throw Exception('Bank account not found with ID: $bankAccountId');
    }

    // Check if account has sufficient balance for expenses
    if (type == TransactionType.expense && !account.hasSufficientBalance(amount)) {
      throw Exception('Insufficient balance. Current balance: ₹${account.balance}, Transaction amount: ₹$amount');
    }

    final transaction = Transaction(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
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
      tags: tags?.join(', '),
      isRecurring: isRecurring,
      referenceNumber: referenceNumber,
    );

    // Update account balance
    if (type == TransactionType.expense) {
      await _accountService.subtractFromBalance(bankAccountId, amount);
    } else {
      await _accountService.addToBalance(bankAccountId, amount);
    }

    // Save transaction
    await _db.transactionsBox.put(transaction.id, transaction);
    
    print('Transaction created: ${transaction.type.displayName} of ₹${transaction.amount}');
    return transaction;
  }

  /// Update an existing transaction
  Future<Transaction> updateTransaction(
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
    final existingTransaction = getTransactionById(transactionId);
    if (existingTransaction == null) {
      throw Exception('Transaction not found with ID: $transactionId');
    }

    // Revert the old transaction's effect on account balance
    if (existingTransaction.type == TransactionType.expense) {
      await _accountService.addToBalance(existingTransaction.bankAccountId, existingTransaction.amount);
    } else {
      await _accountService.subtractFromBalance(existingTransaction.bankAccountId, existingTransaction.amount);
    }

    // Create updated transaction
    final updatedTransaction = existingTransaction.copyWith(
      amount: amount,
      type: type,
      category: category,
      description: description,
      date: date,
      bankAccountId: bankAccountId,
      paymentPlatform: paymentPlatform,
      recipientOrPayer: recipientOrPayer,
      notes: notes,
      tags: tags?.join(', '),
      isRecurring: isRecurring,
      referenceNumber: referenceNumber,
      updatedAt: DateTime.now(),
    );

    // Apply new transaction's effect on account balance
    final newBankAccountId = bankAccountId ?? existingTransaction.bankAccountId;
    final newAmount = amount ?? existingTransaction.amount;
    final newType = type ?? existingTransaction.type;

    if (newType == TransactionType.expense) {
      await _accountService.subtractFromBalance(newBankAccountId, newAmount);
    } else {
      await _accountService.addToBalance(newBankAccountId, newAmount);
    }

    // Save updated transaction
    await _db.transactionsBox.put(transactionId, updatedTransaction);
    
    print('Transaction updated: ${updatedTransaction.description}');
    return updatedTransaction;
  }

  /// Delete a transaction
  Future<void> deleteTransaction(String transactionId) async {
    final transaction = getTransactionById(transactionId);
    if (transaction == null) {
      throw Exception('Transaction not found with ID: $transactionId');
    }

    // Revert the transaction's effect on account balance
    if (transaction.type == TransactionType.expense) {
      await _accountService.addToBalance(transaction.bankAccountId, transaction.amount);
    } else {
      await _accountService.subtractFromBalance(transaction.bankAccountId, transaction.amount);
    }

    await _db.transactionsBox.delete(transactionId);
    print('Transaction deleted: ${transaction.description}');
  }

  /// Search transactions
  List<Transaction> searchTransactions(String query) {
    final searchTerm = query.toLowerCase();
    return getAllTransactions()
        .where((transaction) => transaction.matchesSearch(searchTerm))
        .toList();
  }

  /// Get transactions for current month
  List<Transaction> getCurrentMonthTransactions() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    return getTransactionsByDateRange(startOfMonth, endOfMonth);
  }

  /// Get transactions for current week
  List<Transaction> getCurrentWeekTransactions() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return getTransactionsByDateRange(startOfWeek, endOfWeek);
  }

  /// Get transactions for today
  List<Transaction> getTodayTransactions() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getTransactionsByDateRange(startOfDay, endOfDay);
  }

  /// Calculate total income for a period
  double getTotalIncome({DateTime? startDate, DateTime? endDate, AccountType? accountType}) {
    var transactions = getAllTransactions();
    
    if (startDate != null && endDate != null) {
      transactions = getTransactionsByDateRange(startDate, endDate);
    }
    
    if (accountType != null) {
      transactions = transactions.where((t) => t.accountType == accountType).toList();
    }
    
    return transactions
        .where((transaction) => transaction.type == TransactionType.income)
        .fold(0.0, (total, transaction) => total + transaction.amount);
  }

  /// Calculate total expenses for a period
  double getTotalExpenses({DateTime? startDate, DateTime? endDate, AccountType? accountType}) {
    var transactions = getAllTransactions();
    
    if (startDate != null && endDate != null) {
      transactions = getTransactionsByDateRange(startDate, endDate);
    }
    
    if (accountType != null) {
      transactions = transactions.where((t) => t.accountType == accountType).toList();
    }
    
    return transactions
        .where((transaction) => transaction.type == TransactionType.expense)
        .fold(0.0, (total, transaction) => total + transaction.amount);
  }

  /// Calculate net amount (income - expenses) for a period
  double getNetAmount({DateTime? startDate, DateTime? endDate, AccountType? accountType}) {
    final income = getTotalIncome(startDate: startDate, endDate: endDate, accountType: accountType);
    final expenses = getTotalExpenses(startDate: startDate, endDate: endDate, accountType: accountType);
    return income - expenses;
  }

  /// Get spending by categories
  Map<String, double> getSpendingByCategory({DateTime? startDate, DateTime? endDate, AccountType? accountType}) {
    var transactions = getAllTransactions()
        .where((transaction) => transaction.type == TransactionType.expense)
        .toList();
    
    if (startDate != null && endDate != null) {
      transactions = transactions
          .where((transaction) => 
              transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
              transaction.date.isBefore(endDate.add(const Duration(days: 1))))
          .toList();
    }
    
    if (accountType != null) {
      transactions = transactions.where((t) => t.accountType == accountType).toList();
    }

    final categorySpending = <String, double>{};
    for (final transaction in transactions) {
      final categoryName = transaction.category.name;
      categorySpending[categoryName] = (categorySpending[categoryName] ?? 0) + transaction.amount;
    }
    
    return categorySpending;
  }

  /// Get income by categories
  Map<String, double> getIncomeByCategory({DateTime? startDate, DateTime? endDate, AccountType? accountType}) {
    var transactions = getAllTransactions()
        .where((transaction) => transaction.type == TransactionType.income)
        .toList();
    
    if (startDate != null && endDate != null) {
      transactions = transactions
          .where((transaction) => 
              transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
              transaction.date.isBefore(endDate.add(const Duration(days: 1))))
          .toList();
    }
    
    if (accountType != null) {
      transactions = transactions.where((t) => t.accountType == accountType).toList();
    }

    final categoryIncome = <String, double>{};
    for (final transaction in transactions) {
      final categoryName = transaction.category.name;
      categoryIncome[categoryName] = (categoryIncome[categoryName] ?? 0) + transaction.amount;
    }
    
    return categoryIncome;
  }

  /// Get daily spending for a month
  Map<int, double> getDailySpending(int year, int month) {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 0);
    
    final transactions = getTransactionsByDateRange(startOfMonth, endOfMonth)
        .where((transaction) => transaction.type == TransactionType.expense);
    
    final dailySpending = <int, double>{};
    for (final transaction in transactions) {
      final day = transaction.date.day;
      dailySpending[day] = (dailySpending[day] ?? 0) + transaction.amount;
    }
    
    return dailySpending;
  }

  /// Get transaction statistics
  Map<String, dynamic> getTransactionStats() {
    final allTransactions = getAllTransactions();
    final incomeTransactions = allTransactions.where((t) => t.type == TransactionType.income);
    final expenseTransactions = allTransactions.where((t) => t.type == TransactionType.expense);

    return {
      'totalTransactions': allTransactions.length,
      'incomeTransactions': incomeTransactions.length,
      'expenseTransactions': expenseTransactions.length,
      'totalIncome': getTotalIncome(),
      'totalExpenses': getTotalExpenses(),
      'netAmount': getNetAmount(),
      'averageTransactionAmount': allTransactions.isEmpty ? 0 : 
          allTransactions.fold(0.0, (sum, t) => sum + t.amount) / allTransactions.length,
      'largestExpense': expenseTransactions.isEmpty ? 0 :
          expenseTransactions.map((t) => t.amount).reduce((a, b) => a > b ? a : b),
      'largestIncome': incomeTransactions.isEmpty ? 0 :
          incomeTransactions.map((t) => t.amount).reduce((a, b) => a > b ? a : b),
    };
  }
}