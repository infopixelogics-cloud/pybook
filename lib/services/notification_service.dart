import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/transaction.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Initialize the notification service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Android initialization settings
      const AndroidInitializationSettings androidSettings = 
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings
      const DarwinInitializationSettings iosSettings = 
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      // Combined initialization settings
      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialize
      await _notifications.initialize(settings);
      _isInitialized = true;

      debugPrint('Notification service initialized');
      return true;
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
      return false;
    }
  }

  // Show transaction notification
  Future<void> showTransactionNotification(Transaction transaction) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final isIncome = transaction.type == TransactionType.income;
      final emoji = isIncome ? '💰' : '💸';
      final action = isIncome ? 'received' : 'spent';
      
      // Notification details
      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'transactions',
        'Transaction Alerts',
        channelDescription: 'Notifications for new transactions detected from SMS',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
        color: isIncome ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
        enableVibration: true,
        playSound: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Show notification
      await _notifications.show(
        transaction.id.hashCode,
        '$emoji Transaction Alert',
        'You $action ₹${transaction.amount.toStringAsFixed(2)} ${transaction.recipientOrPayer != null ? 'via ${transaction.recipientOrPayer}' : ''}',
        details,
        payload: transaction.id,
      );

      debugPrint('Transaction notification shown: ${transaction.description}');
    } catch (e) {
      debugPrint('Error showing transaction notification: $e');
    }
  }

  // Show daily summary notification
  Future<void> showDailySummaryNotification({
    required double totalIncome,
    required double totalExpense,
    required int transactionCount,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final netAmount = totalIncome - totalExpense;
      final isPositive = netAmount >= 0;
      final emoji = isPositive ? '📈' : '📉';
      
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'daily_summary',
        'Daily Summary',
        channelDescription: 'Daily transaction summary notifications',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: false,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        999999, // Fixed ID for daily summary
        '$emoji Daily Summary',
        '$transactionCount transactions today. Income: ₹${totalIncome.toStringAsFixed(2)}, Expense: ₹${totalExpense.toStringAsFixed(2)}',
        details,
      );

      debugPrint('Daily summary notification shown');
    } catch (e) {
      debugPrint('Error showing daily summary notification: $e');
    }
  }

  // Request notification permissions
  Future<bool> requestPermissions() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // For Android 13+ (API level 33+), request notification permission
      final bool? result = await _notifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      
      return result ?? true;
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
      return false;
    }
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      debugPrint('All notifications cancelled');
    } catch (e) {
      debugPrint('Error cancelling notifications: $e');
    }
  }

  // Cancel specific notification
  Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
      debugPrint('Notification $id cancelled');
    } catch (e) {
      debugPrint('Error cancelling notification $id: $e');
    }
  }
}