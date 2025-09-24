import 'package:hive_flutter/hive_flutter.dart';
import '../models/bank_account.dart';
import '../models/transaction.dart';
import '../models/transaction_category.dart';
import '../models/account_type.dart';

/// Database Service
/// 
/// Manages all local database operations using Hive
/// Handles initialization, migrations, and data persistence
class DatabaseService {
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();
  
  DatabaseService._();

  // Box names
  static const String _bankAccountsBoxName = 'bank_accounts';
  static const String _transactionsBoxName = 'transactions';
  static const String _categoriesBoxName = 'categories';
  static const String _settingsBoxName = 'settings';

  // Box instances
  Box<BankAccount>? _bankAccountsBox;
  Box<Transaction>? _transactionsBox;
  Box<TransactionCategory>? _categoriesBox;
  Box? _settingsBox;

  /// Initialize the database service
  /// 
  /// This should be called once at app startup before any other operations
  Future<void> initialize() async {
    try {
      // Initialize Hive
      await Hive.initFlutter();

      // Register adapters
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(BankAccountAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TransactionCategoryAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(CategoryTypeAdapter());
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(TransactionAdapter());
      }
      if (!Hive.isAdapterRegistered(4)) {
        Hive.registerAdapter(PaymentPlatformAdapter());
      }
      if (!Hive.isAdapterRegistered(5)) {
        Hive.registerAdapter(TransactionTypeAdapter());
      }
      if (!Hive.isAdapterRegistered(10)) {
        Hive.registerAdapter(AccountTypeAdapter());
      }

      // Open boxes
      _bankAccountsBox = await Hive.openBox<BankAccount>(_bankAccountsBoxName);
      _transactionsBox = await Hive.openBox<Transaction>(_transactionsBoxName);
      _categoriesBox = await Hive.openBox<TransactionCategory>(_categoriesBoxName);
      _settingsBox = await Hive.openBox(_settingsBoxName);

      // Initialize default data if needed
      await _initializeDefaultData();

      print('Database service initialized successfully');
    } catch (e) {
      print('Error initializing database service: $e');
      rethrow;
    }
  }

  /// Initialize default data for first-time users
  Future<void> _initializeDefaultData() async {
    // Initialize default categories if none exist
    if (_categoriesBox!.isEmpty) {
      await _initializeDefaultCategories();
    }

    // Initialize default accounts if none exist
    if (_bankAccountsBox!.isEmpty) {
      await _initializeDefaultAccounts();
    }
  }

  /// Initialize default transaction categories
  Future<void> _initializeDefaultCategories() async {
    for (final category in TransactionCategory.allDefaultCategories) {
      await _categoriesBox!.put(category.id, category);
    }
    print('Default categories initialized');
  }

  /// Initialize default bank accounts
  Future<void> _initializeDefaultAccounts() async {
    final personalAccount = BankAccount(
      id: 'personal_default',
      name: 'Personal Account',
      balance: 0.0,
      accountType: AccountType.personal,
      bankName: 'Default Bank',
      description: 'Your personal expense tracking account',
    );

    final companyAccount = BankAccount(
      id: 'company_default',
      name: 'Pydart Inteli Corp Account',
      balance: 0.0,
      accountType: AccountType.company,
      bankName: 'Corporate Bank',
      description: 'Pydart Inteli Corp Pvt Ltd business account',
    );

    await _bankAccountsBox!.put(personalAccount.id, personalAccount);
    await _bankAccountsBox!.put(companyAccount.id, companyAccount);
    print('Default accounts initialized');
  }

  // Getters for boxes
  Box<BankAccount> get bankAccountsBox {
    if (_bankAccountsBox == null) {
      throw Exception('Database not initialized. Call initialize() first.');
    }
    return _bankAccountsBox!;
  }

  Box<Transaction> get transactionsBox {
    if (_transactionsBox == null) {
      throw Exception('Database not initialized. Call initialize() first.');
    }
    return _transactionsBox!;
  }

  Box<TransactionCategory> get categoriesBox {
    if (_categoriesBox == null) {
      throw Exception('Database not initialized. Call initialize() first.');
    }
    return _categoriesBox!;
  }

  Box get settingsBox {
    if (_settingsBox == null) {
      throw Exception('Database not initialized. Call initialize() first.');
    }
    return _settingsBox!;
  }

  /// Clear all data (useful for testing or reset functionality)
  Future<void> clearAllData() async {
    await _bankAccountsBox?.clear();
    await _transactionsBox?.clear();
    await _categoriesBox?.clear();
    await _settingsBox?.clear();
    await _initializeDefaultData();
    print('All data cleared and reinitialized');
  }

  /// Get database statistics
  Map<String, int> getStats() {
    return {
      'accounts': _bankAccountsBox?.length ?? 0,
      'transactions': _transactionsBox?.length ?? 0,
      'categories': _categoriesBox?.length ?? 0,
      'settings': _settingsBox?.length ?? 0,
    };
  }

  /// Export data to JSON (for backup purposes)
  Future<Map<String, dynamic>> exportData() async {
    final accounts = _bankAccountsBox?.values.map((account) => account.toJson()).toList() ?? [];
    final transactions = _transactionsBox?.values.map((transaction) => transaction.toJson()).toList() ?? [];
    final categories = _categoriesBox?.values.map((category) => category.toJson()).toList() ?? [];
    final settings = Map<String, dynamic>.from(_settingsBox?.toMap() ?? {});

    return {
      'accounts': accounts,
      'transactions': transactions,
      'categories': categories,
      'settings': settings,
      'exportDate': DateTime.now().toIso8601String(),
      'version': '1.0.0',
    };
  }

  /// Import data from JSON (for restore purposes)
  Future<void> importData(Map<String, dynamic> data) async {
    try {
      // Clear existing data
      await clearAllData();

      // Import accounts
      if (data['accounts'] != null) {
        for (final accountJson in data['accounts']) {
          final account = BankAccount.fromJson(accountJson);
          await _bankAccountsBox!.put(account.id, account);
        }
      }

      // Import categories
      if (data['categories'] != null) {
        for (final categoryJson in data['categories']) {
          final category = TransactionCategory.fromJson(categoryJson);
          await _categoriesBox!.put(category.id, category);
        }
      }

      // Import transactions
      if (data['transactions'] != null) {
        for (final transactionJson in data['transactions']) {
          final transaction = Transaction.fromJson(transactionJson);
          await _transactionsBox!.put(transaction.id, transaction);
        }
      }

      // Import settings
      if (data['settings'] != null) {
        for (final entry in data['settings'].entries) {
          await _settingsBox!.put(entry.key, entry.value);
        }
      }

      print('Data imported successfully');
    } catch (e) {
      print('Error importing data: $e');
      rethrow;
    }
  }

  /// Close all database connections
  Future<void> close() async {
    await _bankAccountsBox?.close();
    await _transactionsBox?.close();
    await _categoriesBox?.close();
    await _settingsBox?.close();
    print('Database service closed');
  }

  /// Compact database (optimize storage)
  Future<void> compact() async {
    await _bankAccountsBox?.compact();
    await _transactionsBox?.compact();
    await _categoriesBox?.compact();
    await _settingsBox?.compact();
    print('Database compacted');
  }
}