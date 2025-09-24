import 'package:flutter/foundation.dart';

class SmsParserTestUtil {

  // Sample SMS messages for testing
  static final List<Map<String, dynamic>> sampleMessages = [
    // Federal Bank UPI messages
    {
      'sender': 'FEDBNK',
      'body': 'Rs.500.00 debited from your account ending with 1234 on 24-Sep-25 by UPI to AMAZON PAY INDIA PRIVATE LIMITED. Ref:123456789',
      'expected': {
        'amount': 500.00,
        'merchant': 'AMAZON PAY INDIA PRIVATE LIMITED',
        'isCredit': false,
        'upiApp': null,
      }
    },
    {
      'sender': 'FEDBNK',
      'body': 'Rs.1200.50 credited to your account ending with 5678 on 24-Sep-25 by UPI from JOHN DOE via PhonePe. Ref:987654321',
      'expected': {
        'amount': 1200.50,
        'merchant': 'JOHN DOE',
        'isCredit': true,
        'upiApp': 'PhonePe',
      }
    },
    
    // HDFC Bank messages
    {
      'sender': 'HDFCBK',
      'body': 'Rs.750.00 debited from A/c **1234 at SWIGGY on 24SEP25. Avl Bal:Rs.15000.50',
      'expected': {
        'amount': 750.00,
        'merchant': 'SWIGGY',
        'isCredit': false,
        'upiApp': null,
      }
    },
    {
      'sender': 'HDFCBK', 
      'body': 'Rs.2500.00 credited to A/c **5678 from SALARY TRANSFER on 24SEP25. Avl Bal:Rs.50000.00',
      'expected': {
        'amount': 2500.00,
        'merchant': 'SALARY TRANSFER',
        'isCredit': true,
        'upiApp': null,
      }
    },
    
    // More UPI variations
    {
      'sender': 'FEDBNK',
      'body': 'Rs.99.00 debited from your account ending with 9876 on 24-Sep-25 by UPI to ZOMATO LTD via GooglePay. Ref:456789123',
      'expected': {
        'amount': 99.00,
        'merchant': 'ZOMATO LTD',
        'isCredit': false,
        'upiApp': 'Google Pay',
      }
    },
    {
      'sender': 'HDFCBK',
      'body': 'Rs.1500.00 debited from A/c **2468 at UBER INDIA via PAYTM on 24SEP25. Avl Bal:Rs.8500.25',
      'expected': {
        'amount': 1500.00,
        'merchant': 'UBER INDIA',
        'isCredit': false,
        'upiApp': 'Paytm',
      }
    }
  ];

  // Test all sample messages and return results
  static Future<List<Map<String, dynamic>>> testAllSamples() async {
    final results = <Map<String, dynamic>>[];
    
    debugPrint('\n🧪 Starting SMS Parser Tests\n');
    
    for (int i = 0; i < sampleMessages.length; i++) {
      final sample = sampleMessages[i];
      final result = await _testSingleMessage(i + 1, sample);
      results.add(result);
    }
    
    final passed = results.where((r) => r['passed'] == true).length;
    final total = results.length;
    
    debugPrint('\n📊 Test Results: $passed/$total passed');
    
    return results;
  }

  // Test a single SMS message
  static Future<Map<String, dynamic>> _testSingleMessage(
      int testNumber, Map<String, dynamic> sample) async {
    
    debugPrint('Test $testNumber: ${sample['sender']} - ${sample['body']}');
    
    try {
      // Extract transaction data using the SMS service method
      // We need to access the private method, so we'll recreate the logic here
      final extracted = _extractTransactionDataForTest(sample['body']);
      final expected = sample['expected'];
      
      bool passed = true;
      final errors = <String>[];
      
      if (extracted == null) {
        passed = false;
        errors.add('Failed to extract any data');
      } else {
        // Check amount
        if ((extracted['amount'] as double).toStringAsFixed(2) != 
            (expected['amount'] as double).toStringAsFixed(2)) {
          passed = false;
          errors.add('Amount mismatch: got ${extracted['amount']}, expected ${expected['amount']}');
        }
        
        // Check merchant (case insensitive)
        if (extracted['merchant'].toString().toLowerCase() != 
            expected['merchant'].toString().toLowerCase()) {
          passed = false;
          errors.add('Merchant mismatch: got "${extracted['merchant']}", expected "${expected['merchant']}"');
        }
        
        // Check credit/debit
        if (extracted['isCredit'] != expected['isCredit']) {
          passed = false;
          errors.add('Transaction type mismatch: got ${extracted['isCredit']}, expected ${expected['isCredit']}');
        }
        
        // Check UPI app (if expected)
        if (expected['upiApp'] != null && extracted['upiApp'] != expected['upiApp']) {
          passed = false;
          errors.add('UPI app mismatch: got "${extracted['upiApp']}", expected "${expected['upiApp']}"');
        }
      }
      
      if (passed) {
        debugPrint('✅ Test $testNumber PASSED');
      } else {
        debugPrint('❌ Test $testNumber FAILED: ${errors.join(', ')}');
      }
      
      return {
        'testNumber': testNumber,
        'sample': sample,
        'extracted': extracted,
        'expected': expected,
        'passed': passed,
        'errors': errors,
      };
      
    } catch (e) {
      debugPrint('❌ Test $testNumber ERROR: $e');
      return {
        'testNumber': testNumber,
        'sample': sample,
        'extracted': null,
        'expected': sample['expected'],
        'passed': false,
        'errors': ['Exception: $e'],
      };
    }
  }

  // Replicate the extraction logic for testing (since the SMS service method is private)
  static Map<String, dynamic>? _extractTransactionDataForTest(String smsBody) {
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
      upiApp = _extractUpiAppForTest(smsBody);
    } else {
      // Try HDFC debit pattern
      match = hdfcDebitRegex.firstMatch(text);
      if (match != null) {
        amount = double.tryParse(match.group(1) ?? '0');
        merchant = match.group(2)?.trim();
        isCredit = false;
        upiApp = _extractUpiAppForTest(smsBody);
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

  // Extract UPI app name for testing
  static String? _extractUpiAppForTest(String smsBody) {
    final lowerText = smsBody.toLowerCase();
    
    final upiApps = {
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
    
    for (final entry in upiApps.entries) {
      if (lowerText.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  // Generate test report
  static String generateTestReport(List<Map<String, dynamic>> results) {
    final buffer = StringBuffer();
    buffer.writeln('SMS Parser Test Report');
    buffer.writeln('====================');
    buffer.writeln();
    
    final passed = results.where((r) => r['passed'] == true).length;
    final total = results.length;
    
    buffer.writeln('Summary: $passed/$total tests passed (${(passed/total*100).toStringAsFixed(1)}%)');
    buffer.writeln();
    
    for (final result in results) {
      buffer.writeln('Test ${result['testNumber']}: ${result['passed'] ? 'PASS' : 'FAIL'}');
      if (!result['passed']) {
        for (final error in result['errors']) {
          buffer.writeln('  Error: $error');
        }
      }
      buffer.writeln();
    }
    
    return buffer.toString();
  }
}