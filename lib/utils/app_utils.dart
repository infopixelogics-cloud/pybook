import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_category.dart';
import '../models/account_type.dart';

/// Helper Utilities
/// 
/// Provides various helper functions and utilities used throughout the app
class AppUtils {
  static const Uuid _uuid = Uuid();

  /// Generate a unique ID
  static String generateId([String? prefix]) {
    final id = _uuid.v4();
    return prefix != null ? '${prefix}_$id' : id;
  }

  /// Generate transaction ID
  static String generateTransactionId() {
    return generateId('txn');
  }

  /// Generate account ID
  static String generateAccountId() {
    return generateId('acc');
  }

  /// Generate category ID
  static String generateCategoryId() {
    return generateId('cat');
  }

  /// Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Validate phone number (Indian format)
  static bool isValidPhoneNumber(String phone) {
    // Remove any non-digit characters
    final digitsOnly = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    // Check if it's a valid Indian mobile number
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digitsOnly);
  }

  /// Validate amount (positive number with up to 2 decimal places)
  static bool isValidAmount(String amount) {
    if (amount.isEmpty) return false;
    
    final parsedAmount = double.tryParse(amount);
    if (parsedAmount == null || parsedAmount <= 0) return false;
    
    // Check for maximum 2 decimal places
    if (amount.contains('.')) {
      final decimalPart = amount.split('.')[1];
      return decimalPart.length <= 2;
    }
    
    return true;
  }

  /// Parse amount string to double
  static double? parseAmount(String amount) {
    if (!isValidAmount(amount)) return null;
    return double.tryParse(amount);
  }

  /// Clean and format phone number
  static String formatPhoneNumber(String phone) {
    final digitsOnly = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    if (digitsOnly.length == 10) {
      return '+91 ${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5)}';
    }
    
    return phone;
  }

  /// Get color from hex string
  static int getColorFromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return int.parse(buffer.toString(), radix: 16);
  }

  /// Convert color to hex string
  static String colorToHex(int color) {
    return '#${color.toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  /// Get initials from a name
  static String getInitials(String name, {int maxLength = 2}) {
    if (name.isEmpty) return '';
    
    final words = name.trim().split(' ');
    final initials = words
        .where((word) => word.isNotEmpty)
        .take(maxLength)
        .map((word) => word[0].toUpperCase())
        .join();
    
    return initials;
  }

  /// Check if two dates are on the same day
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  /// Check if date is yesterday
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }

  /// Get start of day
  static DateTime getStartOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Get end of day
  static DateTime getEndOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  /// Get start of month
  static DateTime getStartOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Get end of month
  static DateTime getEndOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0, 23, 59, 59, 999);
  }

  /// Get start of week (Monday)
  static DateTime getStartOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return getStartOfDay(date.subtract(Duration(days: daysFromMonday)));
  }

  /// Get end of week (Sunday)
  static DateTime getEndOfWeek(DateTime date) {
    final daysToSunday = 7 - date.weekday;
    return getEndOfDay(date.add(Duration(days: daysToSunday)));
  }

  /// Get age of date in days
  static int getDaysOld(DateTime date) {
    return DateTime.now().difference(date).inDays;
  }

  /// Debounce function calls
  static Timer? _debounceTimer;
  static void debounce(Function() function, Duration delay) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, function);
  }

  /// Get category icon name for Material Icons
  static String getCategoryIconName(TransactionCategory category) {
    // Map common category names to Material Icons
    final iconMap = {
      'food': 'restaurant',
      'transport': 'directions_car',
      'shopping': 'shopping_cart',
      'entertainment': 'movie',
      'utilities': 'electrical_services',
      'healthcare': 'medical_services',
      'education': 'school',
      'salary': 'account_balance_wallet',
      'business': 'business',
      'investment': 'trending_up',
    };

    final categoryName = category.name.toLowerCase();
    for (final entry in iconMap.entries) {
      if (categoryName.contains(entry.key)) {
        return entry.value;
      }
    }

    // Return category's own icon or default
    return category.iconName.isNotEmpty ? category.iconName : 'category';
  }

  /// Get payment platform icon name
  static String getPaymentPlatformIconName(String platform) {
    switch (platform.toLowerCase()) {
      case 'cash':
        return 'money';
      case 'card':
      case 'debit':
      case 'credit':
        return 'credit_card';
      case 'upi':
        return 'smartphone';
      case 'netbanking':
      case 'net_banking':
        return 'account_balance';
      case 'cheque':
        return 'receipt';
      case 'wallet':
      case 'digital_wallet':
        return 'account_balance_wallet';
      case 'transfer':
      case 'bank_transfer':
        return 'swap_horiz';
      default:
        return 'payment';
    }
  }

  /// Get account type display name
  static String getAccountTypeDisplayName(AccountType accountType) {
    switch (accountType) {
      case AccountType.personal:
        return 'Personal';
      case AccountType.company:
        return 'Company';
    }
  }

  /// Get account type icon name
  static String getAccountTypeIconName(AccountType accountType) {
    switch (accountType) {
      case AccountType.personal:
        return 'person';
      case AccountType.company:
        return 'business';
    }
  }

  /// Calculate percentage
  static double calculatePercentage(double value, double total) {
    if (total == 0) return 0;
    return (value / total) * 100;
  }

  /// Round to nearest multiple
  static double roundToNearest(double value, double multiple) {
    return (value / multiple).round() * multiple;
  }

  /// Clamp value between min and max
  static T clamp<T extends num>(T value, T min, T max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  /// Check if string is null or empty
  static bool isNullOrEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  /// Get safe string (returns empty string if null)
  static String safeString(String? value) {
    return value ?? '';
  }

  /// Capitalize first letter
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Convert string to title case
  static String toTitleCase(String text) {
    return text.split(' ').map(capitalize).join(' ');
  }

  /// Remove all whitespace
  static String removeWhitespace(String text) {
    return text.replaceAll(RegExp(r'\s+'), '');
  }

  /// Check if device is in dark mode
  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }
}