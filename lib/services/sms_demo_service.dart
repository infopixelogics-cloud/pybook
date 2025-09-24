import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';
import '../models/transaction.dart';
import '../models/transaction_category.dart';

class SmsMonitoringDemoService {
  static final SmsMonitoringDemoService _instance = SmsMonitoringDemoService._internal();
  factory SmsMonitoringDemoService() => _instance;
  SmsMonitoringDemoService._internal();

  // Create a demo transaction to test notifications
  Future<void> createDemoTransaction() async {
    try {
      final databaseService = DatabaseService.instance;
      final accounts = databaseService.bankAccountsBox.values.toList();
      
      if (accounts.isEmpty) {
        debugPrint('No accounts available for demo transaction');
        return;
      }

      final categories = TransactionCategory.defaultExpenseCategories;
      final foodCategory = categories.firstWhere((cat) => cat.id == 'exp_food');

      // Create a demo transaction
      final demoTransaction = Transaction(
        id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        amount: 250.00,
        type: TransactionType.expense,
        category: foodCategory,
        description: 'Demo: SWIGGY ORDER - Auto detected from SMS',
        date: DateTime.now(),
        accountType: accounts.first.accountType,
        bankAccountId: accounts.first.id,
        paymentPlatform: PaymentPlatform.upi,
        recipientOrPayer: 'SWIGGY',
        notes: 'Demo transaction created from SMS monitoring test',
        tags: 'auto-detected, sms, demo',
        referenceNumber: 'DEMO123456789',
      );

      // Save to database
      await databaseService.transactionsBox.put(demoTransaction.id, demoTransaction);
      
      // Update account balance
      final account = accounts.first;
      account.balance -= demoTransaction.amount;
      await databaseService.bankAccountsBox.put(account.id, account);

      // Show notification
      await NotificationService().showTransactionNotification(demoTransaction);
      
      debugPrint('Demo transaction created successfully: ${demoTransaction.description}');
      
    } catch (e) {
      debugPrint('Error creating demo transaction: $e');
    }
  }

  // Simulate multiple demo transactions
  Future<void> createMultipleDemoTransactions() async {
    final demoTransactions = [
      {
        'amount': 125.50,
        'merchant': 'ZOMATO',
        'upiApp': 'PhonePe',
        'category': 'exp_food',
      },
      {
        'amount': 45.00,
        'merchant': 'METRO CARD RECHARGE',
        'upiApp': 'Google Pay',
        'category': 'exp_transport',
      },
      {
        'amount': 1200.00,
        'merchant': 'AMAZON PAY INDIA',
        'upiApp': 'Amazon Pay',
        'category': 'exp_shopping',
      },
      {
        'amount': 850.00,
        'merchant': 'AIRTEL PREPAID',
        'upiApp': null,
        'category': 'exp_utilities',
      },
    ];

    for (int i = 0; i < demoTransactions.length; i++) {
      await Future.delayed(const Duration(seconds: 2));
      await _createSpecificDemoTransaction(demoTransactions[i]);
    }
  }

  Future<void> _createSpecificDemoTransaction(Map<String, dynamic> data) async {
    try {
      final databaseService = DatabaseService.instance;
      final accounts = databaseService.bankAccountsBox.values.toList();
      
      if (accounts.isEmpty) return;

      final categories = TransactionCategory.defaultExpenseCategories;
      final category = categories.firstWhere(
        (cat) => cat.id == data['category'],
        orElse: () => categories.first,
      );

      final demoTransaction = Transaction(
        id: 'demo_${DateTime.now().millisecondsSinceEpoch}_${data['merchant']}',
        amount: data['amount'] as double,
        type: TransactionType.expense,
        category: category,
        description: 'Auto: ${data['merchant']}${data['upiApp'] != null ? ' - ${data['upiApp']}' : ''}',
        date: DateTime.now(),
        accountType: accounts.first.accountType,
        bankAccountId: accounts.first.id,
        paymentPlatform: data['upiApp'] != null ? PaymentPlatform.upi : PaymentPlatform.bankTransfer,
        recipientOrPayer: data['merchant'],
        notes: 'Automatically detected from SMS: Demo transaction',
        tags: 'auto-detected, sms, demo',
        referenceNumber: 'DEMO${DateTime.now().millisecondsSinceEpoch}',
      );

      // Save to database
      await databaseService.transactionsBox.put(demoTransaction.id, demoTransaction);
      
      // Update account balance
      final account = accounts.first;
      account.balance -= demoTransaction.amount;
      await databaseService.bankAccountsBox.put(account.id, account);

      // Show notification
      await NotificationService().showTransactionNotification(demoTransaction);
      
      debugPrint('Demo transaction created: ${demoTransaction.description}');
      
    } catch (e) {
      debugPrint('Error creating specific demo transaction: $e');
    }
  }
}