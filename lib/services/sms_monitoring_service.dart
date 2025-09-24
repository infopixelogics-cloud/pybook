import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:telephony/telephony.dart';
import '../models/transaction.dart';
import '../models/transaction_category.dart';
import '../models/account_type.dart';
import '../models/bank_account.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class SmsMonitoringService {
  static final SmsMonitoringService _instance = SmsMonitoringService._internal();
  factory SmsMonitoringService() => _instance;
  SmsMonitoringService._internal();

  final Telephony telephony = Telephony.instance;
  bool _isMonitoring = false;

  // Common bank sender patterns
  final List<String> _bankSenders = [
    'FEDBNK',
    'HDFCBK',
    'ICICIB',
    'SBIINB',
    'AXISBK',
    'KOTAKB',
    'YESBK',
    'INDUSB',
    'PNBBK',
    'CANBK',
  ];

  // UPI app patterns for extraction
  final Map<String, String> _upiApps = {
    'phonepe': 'PhonePe',
    'googlepay': 'Google Pay',
    'gpay': 'Google Pay',
    'paytm': 'Paytm',
    'amazonpay': 'Amazon Pay',
    'whatsapp': 'WhatsApp Pay',
    'bhim': 'BHIM',
    'mobikwik': 'MobiKwik',
    'freecharge': 'FreeCharge',
    'jiomoney': 'JioMoney',
  };

  // Start monitoring SMS
  Future<bool> startMonitoring() async {
    if (_isMonitoring) return true;

    try {
      // Request SMS permission
      bool? hasPermission = await telephony.requestSmsPermissions;
      if (hasPermission != true) {
        debugPrint('SMS permission denied');
        return false;
      }

      // Register SMS listener
      telephony.listenIncomingSms(
        onNewMessage: _handleSmsReceived,
        listenInBackground: true,
      );
      
      _isMonitoring = true;
      debugPrint('SMS monitoring started');
      return true;
    } catch (e) {
      debugPrint('Error starting SMS monitoring: $e');
      return false;
    }
  }

  // Stop monitoring SMS
  void stopMonitoring() {
    _isMonitoring = false;
    debugPrint('SMS monitoring stopped');
  }

  // Handle incoming SMS
  void _handleSmsReceived(SmsMessage message) {
    debugPrint('Received SMS from: ${message.address}');
    debugPrint('SMS body: ${message.body}');

    // Check if it's from a known bank
    if (_isBankSms(message.address ?? '')) {
      _processBankSms(message);
    }
  }

  // Check if SMS is from a bank
  bool _isBankSms(String sender) {
    return _bankSenders.any((bank) => 
        sender.toUpperCase().contains(bank));
  }

  // Process bank SMS and extract transaction data
  Future<void> _processBankSms(SmsMessage sms) async {
    try {
      final transactionData = _extractTransactionData(sms.body ?? '');
      
      if (transactionData != null) {
        await _createAutoTransaction(transactionData, sms.address ?? '');
      }
    } catch (e) {
      debugPrint('Error processing bank SMS: $e');
    }
  }

  // Extract transaction data from SMS text
  Map<String, dynamic>? _extractTransactionData(String smsBody) {
    final text = smsBody.toLowerCase();
    
    // Federal Bank UPI pattern
    final federalUpiRegex = RegExp(
      r'rs\.?\s*(\d+(?:\.\d{2})?)\s+(?:debited|credited).*?upi.*?to\s+([^\.]+)',
      caseSensitive: false
    );
    
    // HDFC Bank patterns
    final hdfcDebitRegex = RegExp(
      r'rs\.?\s*(\d+(?:\.\d{2})?)\s+debited.*?(?:at|to)\s+([^\.]+)',
      caseSensitive: false
    );
    
    final hdfcCreditRegex = RegExp(
      r'rs\.?\s*(\d+(?:\.\d{2})?)\s+credited.*?from\s+([^\.]+)',
      caseSensitive: false
    );

    Match? match;
    bool isCredit = false;
    String? merchant;
    double? amount;
    String? upiApp;

    // Try Federal Bank UPI pattern
    match = federalUpiRegex.firstMatch(text);
    if (match != null) {
      amount = double.tryParse(match.group(1) ?? '0');
      merchant = match.group(2)?.trim();
      isCredit = text.contains('credited');
      upiApp = _extractUpiApp(smsBody);
    } else {
      // Try HDFC debit pattern
      match = hdfcDebitRegex.firstMatch(text);
      if (match != null) {
        amount = double.tryParse(match.group(1) ?? '0');
        merchant = match.group(2)?.trim();
        isCredit = false;
        upiApp = _extractUpiApp(smsBody);
      } else {
        // Try HDFC credit pattern
        match = hdfcCreditRegex.firstMatch(text);
        if (match != null) {
          amount = double.tryParse(match.group(1) ?? '0');
          merchant = match.group(2)?.trim();
          isCredit = true;
        }
      }
    }

    if (amount != null && merchant != null && amount > 0) {
      return {
        'amount': amount,
        'merchant': merchant,
        'isCredit': isCredit,
        'upiApp': upiApp,
        'fullText': smsBody,
      };
    }

    return null;
  }

  // Extract UPI app name from SMS
  String? _extractUpiApp(String smsBody) {
    final lowerText = smsBody.toLowerCase();
    
    for (final entry in _upiApps.entries) {
      if (lowerText.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  // Create automatic transaction from SMS data
  Future<void> _createAutoTransaction(
      Map<String, dynamic> data, String bankSender) async {
    try {
      final databaseService = DatabaseService.instance;
      final accounts = databaseService.bankAccountsBox.values.toList();
      
      if (accounts.isEmpty) {
        debugPrint('No accounts found for auto transaction');
        return;
      }

      // Find matching account or use first available
      BankAccount? account = accounts.firstWhere(
        (acc) => bankSender.toUpperCase().contains(acc.bankName.toUpperCase().substring(0, 3)),
        orElse: () => accounts.first,
      );

      final category = _categorizeTransaction(
        data['merchant'] as String,
        data['amount'] as double,
      );

      final transaction = Transaction(
        id: _generateId(),
        amount: data['amount'] as double,
        type: (data['isCredit'] as bool) ? TransactionType.income : TransactionType.expense,
        category: category,
        description: 'Auto: ${data['merchant']} - ${data['upiApp'] ?? 'Bank Transfer'}',
        date: DateTime.now(),
        accountType: account.accountType,
        bankAccountId: account.id,
        paymentPlatform: data['upiApp'] != null ? PaymentPlatform.upi : PaymentPlatform.bankTransfer,
        recipientOrPayer: data['merchant'],
        notes: 'Automatically detected from SMS: ${data['fullText']}',
        tags: 'auto-detected, sms',
        referenceNumber: null,
      );

      // Save transaction
      await databaseService.transactionsBox.put(transaction.id, transaction);
      
      // Update account balance
      if (transaction.type == TransactionType.income) {
        account.balance += transaction.amount;
      } else {
        account.balance -= transaction.amount;
      }
      await databaseService.bankAccountsBox.put(account.id, account);

      debugPrint('Auto transaction created: ${transaction.description}');
      
      // Show notification
      await NotificationService().showTransactionNotification(transaction);
      
    } catch (e) {
      debugPrint('Error creating auto transaction: $e');
    }
  }

  // AI-powered transaction categorization
  TransactionCategory _categorizeTransaction(String merchant, double amount) {
    final lowerMerchant = merchant.toLowerCase();
    final categories = TransactionCategory.defaultExpenseCategories;
    
    // Food & Dining
    if (_containsAny(lowerMerchant, [
      'restaurant', 'cafe', 'pizza', 'burger', 'food', 'kitchen',
      'swiggy', 'zomato', 'ubereats', 'dominos', 'mcdonalds', 'kfc',
      'starbucks', 'subway', 'dunkin', 'dosa', 'biryani', 'hotel'
    ])) {
      return categories.firstWhere((cat) => cat.id == 'exp_food');
    }
    
    // Shopping
    if (_containsAny(lowerMerchant, [
      'amazon', 'flipkart', 'myntra', 'ajio', 'nykaa', 'meesho',
      'shop', 'store', 'mall', 'market', 'retail', 'clothing',
      'electronics', 'mobile', 'laptop', 'fashion'
    ])) {
      return categories.firstWhere((cat) => cat.id == 'exp_shopping');
    }
    
    // Transportation
    if (_containsAny(lowerMerchant, [
      'uber', 'ola', 'rapido', 'metro', 'bus', 'taxi', 'auto',
      'petrol', 'diesel', 'fuel', 'parking', 'toll', 'transport'
    ])) {
      return categories.firstWhere((cat) => cat.id == 'exp_transport');
    }
    
    // Entertainment
    if (_containsAny(lowerMerchant, [
      'netflix', 'prime', 'hotstar', 'spotify', 'youtube', 'movie',
      'cinema', 'pvr', 'inox', 'bookmyshow', 'game', 'entertainment'
    ])) {
      return categories.firstWhere((cat) => cat.id == 'exp_entertainment');
    }
    
    // Healthcare
    if (_containsAny(lowerMerchant, [
      'hospital', 'clinic', 'doctor', 'medicine', 'pharmacy',
      'apollo', '1mg', 'netmeds', 'health', 'medical'
    ])) {
      return categories.firstWhere((cat) => cat.id == 'exp_healthcare');
    }
    
    // Education
    if (_containsAny(lowerMerchant, [
      'school', 'college', 'university', 'course', 'education',
      'byju', 'unacademy', 'vedantu', 'coaching', 'tuition'
    ])) {
      return categories.firstWhere((cat) => cat.id == 'exp_education');
    }
    
    // Utilities
    if (_containsAny(lowerMerchant, [
      'electricity', 'water', 'gas', 'internet', 'mobile', 'recharge',
      'airtel', 'jio', 'vodafone', 'bsnl', 'utility', 'bill'
    ])) {
      return categories.firstWhere((cat) => cat.id == 'exp_utilities');
    }
    
    // Default to "Other Expenses"
    return categories.firstWhere((cat) => cat.id == 'exp_other');
  }

  // Helper method to check if string contains any of the keywords
  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }



  // Generate unique ID
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           Random().nextInt(1000).toString();
  }

  // Get monitoring status
  bool get isMonitoring => _isMonitoring;
}