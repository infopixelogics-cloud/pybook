import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:telephony/telephony.dart';

class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  // Check if SMS permissions are granted
  Future<bool> hasSmsPermissions() async {
    try {
      final smsPermission = await Permission.sms.status;
      final readSmsPermission = await Permission.sms.status;
      
      return smsPermission.isGranted && readSmsPermission.isGranted;
    } catch (e) {
      debugPrint('Error checking SMS permissions: $e');
      return false;
    }
  }

  // Request SMS permissions
  Future<bool> requestSmsPermissions() async {
    try {
      // Use telephony plugin for SMS permissions as it's more reliable
      final telephony = Telephony.instance;
      final hasPermission = await telephony.requestSmsPermissions;
      
      if (hasPermission == true) {
        debugPrint('SMS permissions granted');
        return true;
      } else {
        debugPrint('SMS permissions denied');
        return false;
      }
    } catch (e) {
      debugPrint('Error requesting SMS permissions: $e');
      return false;
    }
  }

  // Check if notification permissions are granted
  Future<bool> hasNotificationPermissions() async {
    try {
      final notificationPermission = await Permission.notification.status;
      return notificationPermission.isGranted;
    } catch (e) {
      debugPrint('Error checking notification permissions: $e');
      return false;
    }
  }

  // Request notification permissions
  Future<bool> requestNotificationPermissions() async {
    try {
      final result = await Permission.notification.request();
      
      if (result.isGranted) {
        debugPrint('Notification permissions granted');
        return true;
      } else {
        debugPrint('Notification permissions denied');
        return false;
      }
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
      return false;
    }
  }

  // Request all required permissions for SMS monitoring
  Future<bool> requestAllPermissions() async {
    try {
      final smsGranted = await requestSmsPermissions();
      final notificationGranted = await requestNotificationPermissions();
      
      final allGranted = smsGranted && notificationGranted;
      
      if (allGranted) {
        debugPrint('All permissions granted for SMS monitoring');
      } else {
        debugPrint('Some permissions denied. SMS: $smsGranted, Notifications: $notificationGranted');
      }
      
      return allGranted;
    } catch (e) {
      debugPrint('Error requesting all permissions: $e');
      return false;
    }
  }

  // Check if all required permissions are granted
  Future<bool> hasAllPermissions() async {
    try {
      final smsGranted = await hasSmsPermissions();
      final notificationGranted = await hasNotificationPermissions();
      
      return smsGranted && notificationGranted;
    } catch (e) {
      debugPrint('Error checking all permissions: $e');
      return false;
    }
  }

  // Open app settings for manual permission management
  Future<void> openAppSettings() async {
    try {
      await openAppSettings();
      debugPrint('Opened app settings for manual permission management');
    } catch (e) {
      debugPrint('Error opening app settings: $e');
    }
  }

  // Get permission status details for debugging
  Future<Map<String, String>> getPermissionStatusDetails() async {
    final statuses = <String, String>{};
    
    try {
      final smsStatus = await Permission.sms.status;
      final notificationStatus = await Permission.notification.status;
      
      statuses['SMS'] = smsStatus.toString();
      statuses['Notifications'] = notificationStatus.toString();
      
      debugPrint('Permission Status: $statuses');
    } catch (e) {
      debugPrint('Error getting permission status details: $e');
      statuses['Error'] = e.toString();
    }
    
    return statuses;
  }
}