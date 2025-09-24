import 'package:intl/intl.dart';
import '../models/transaction.dart';

/// Formatting Utilities
/// 
/// Provides consistent formatting for currency, dates, and other data
class FormatUtils {
  // Currency formatter for Indian Rupees
  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  // Compact currency formatter (shows K, L, Cr for large numbers)
  static final NumberFormat _compactCurrencyFormatter = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
  );

  // Date formatters
  static final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  static final DateFormat _timeFormatter = DateFormat('hh:mm a');
  static final DateFormat _dateTimeFormatter = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _monthYearFormatter = DateFormat('MMM yyyy');
  static final DateFormat _dayMonthFormatter = DateFormat('dd MMM');

  /// Format currency amount
  /// 
  /// [amount] - Amount to format
  /// [showSymbol] - Whether to show currency symbol (default: true)
  /// [compact] - Whether to use compact format for large numbers (default: false)
  static String formatCurrency(double amount, {bool showSymbol = true, bool compact = false}) {
    if (compact && amount.abs() >= 100000) {
      return _compactCurrencyFormatter.format(amount);
    }
    
    if (showSymbol) {
      return _currencyFormatter.format(amount);
    } else {
      return amount.toStringAsFixed(2);
    }
  }

  /// Format currency amount with sign (+ for income, - for expenses)
  /// 
  /// [amount] - Amount to format
  /// [isIncome] - Whether this is income (true) or expense (false)
  static String formatCurrencyWithSign(double amount, bool isIncome) {
    final sign = isIncome ? '+' : '-';
    return '$sign${formatCurrency(amount.abs())}';
  }

  /// Format transaction amount based on type
  /// 
  /// [transaction] - Transaction to format
  static String formatTransactionAmount(Transaction transaction) {
    return formatCurrencyWithSign(transaction.amount, transaction.type == TransactionType.income);
  }

  /// Format date in user-friendly format
  /// 
  /// [date] - Date to format
  /// [includeTime] - Whether to include time (default: false)
  static String formatDate(DateTime date, {bool includeTime = false}) {
    if (includeTime) {
      return _dateTimeFormatter.format(date);
    } else {
      return _dateFormatter.format(date);
    }
  }

  /// Format time only
  /// 
  /// [dateTime] - DateTime to extract time from
  static String formatTime(DateTime dateTime) {
    return _timeFormatter.format(dateTime);
  }

  /// Format date relative to today (Today, Yesterday, or date)
  /// 
  /// [date] - Date to format
  static String formatDateRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else if (now.difference(dateOnly).inDays < 7) {
      return DateFormat('EEEE').format(date); // Day of week
    } else {
      return _dateFormatter.format(date);
    }
  }

  /// Format month and year
  /// 
  /// [date] - Date to format
  static String formatMonthYear(DateTime date) {
    return _monthYearFormatter.format(date);
  }

  /// Format day and month
  /// 
  /// [date] - Date to format
  static String formatDayMonth(DateTime date) {
    return _dayMonthFormatter.format(date);
  }

  /// Format percentage
  /// 
  /// [value] - Value between 0 and 1
  /// [decimalPlaces] - Number of decimal places (default: 1)
  static String formatPercentage(double value, {int decimalPlaces = 1}) {
    return '${(value * 100).toStringAsFixed(decimalPlaces)}%';
  }

  /// Format large numbers in a compact way
  /// 
  /// [number] - Number to format
  static String formatCompactNumber(double number) {
    if (number >= 10000000) { // 1 Crore
      return '${(number / 10000000).toStringAsFixed(1)}Cr';
    } else if (number >= 100000) { // 1 Lakh
      return '${(number / 100000).toStringAsFixed(1)}L';
    } else if (number >= 1000) { // 1 Thousand
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return number.toStringAsFixed(0);
    }
  }

  /// Capitalize first letter of each word
  /// 
  /// [text] - Text to capitalize
  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  /// Truncate text with ellipsis
  /// 
  /// [text] - Text to truncate
  /// [maxLength] - Maximum length before truncation
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 3)}...';
  }

  /// Format duration in human-readable format
  /// 
  /// [duration] - Duration to format
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays == 1 ? '' : 's'}';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours == 1 ? '' : 's'}';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes == 1 ? '' : 's'}';
    } else {
      return 'Just now';
    }
  }

  /// Format file size
  /// 
  /// [bytes] - Size in bytes
  static String formatFileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '$bytes B';
    }
  }

  /// Get ordinal suffix for numbers (1st, 2nd, 3rd, 4th, etc.)
  /// 
  /// [number] - Number to get suffix for
  static String getOrdinalSuffix(int number) {
    if (number >= 11 && number <= 13) {
      return 'th';
    }
    
    switch (number % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  /// Format number with ordinal suffix
  /// 
  /// [number] - Number to format
  static String formatOrdinal(int number) {
    return '$number${getOrdinalSuffix(number)}';
  }
}