import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'sms_monitoring_service.dart';
import 'notification_service.dart';
import 'database_service.dart';

class BackgroundSmsService {
  static final BackgroundSmsService _instance = BackgroundSmsService._internal();
  factory BackgroundSmsService() => _instance;
  BackgroundSmsService._internal();

  // Initialize and configure background service
  Future<bool> initializeService() async {
    try {
      final service = FlutterBackgroundService();
      
      await service.configure(
        androidConfiguration: AndroidConfiguration(
          onStart: onStart,
          autoStart: true,
          isForegroundMode: true,
          notificationChannelId: 'pybook_sms_monitoring',
          initialNotificationTitle: 'PyBook SMS Monitor',
          initialNotificationContent: 'Monitoring SMS for transactions',
          foregroundServiceNotificationId: 888,
        ),
        iosConfiguration: IosConfiguration(
          autoStart: true,
          onForeground: onStart,
          onBackground: onIosBackground,
        ),
      );
      
      debugPrint('Background SMS service initialized');
      return true;
    } catch (e) {
      debugPrint('Error initializing background service: $e');
      return false;
    }
  }

  // Start the background service
  Future<bool> startService() async {
    try {
      final service = FlutterBackgroundService();
      final isRunning = await service.isRunning();
      
      if (!isRunning) {
        await service.startService();
        debugPrint('Background SMS service started');
      } else {
        debugPrint('Background SMS service already running');
      }
      
      return true;
    } catch (e) {
      debugPrint('Error starting background service: $e');
      return false;
    }
  }

  // Stop the background service
  Future<void> stopService() async {
    try {
      final service = FlutterBackgroundService();
      service.invoke('stopService');
      debugPrint('Background SMS service stopped');
    } catch (e) {
      debugPrint('Error stopping background service: $e');
    }
  }

  // Check if service is running
  Future<bool> isServiceRunning() async {
    try {
      final service = FlutterBackgroundService();
      return await service.isRunning();
    } catch (e) {
      debugPrint('Error checking service status: $e');
      return false;
    }
  }
}

// Background service entry point
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  
  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });
    
    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }
  
  service.on('stopService').listen((event) {
    service.stopSelf();
  });
  
  // Initialize services
  try {
    await DatabaseService.instance.initialize();
    await NotificationService().initialize();
    
    final smsService = SmsMonitoringService();
    await smsService.startMonitoring();
    
    debugPrint('Background SMS monitoring started');
    
    // Update notification periodically
    Timer.periodic(const Duration(minutes: 30), (timer) async {
      if (service is AndroidServiceInstance) {
        await service.setForegroundNotificationInfo(
          title: "PyBook SMS Monitor",
          content: "Active - Monitoring transactions (${DateTime.now().toString().split('.')[0]})",
        );
      }
    });
    
  } catch (e) {
    debugPrint('Error in background service: $e');
  }
}

// iOS background handler
@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  
  try {
    // iOS has limited background capabilities
    // SMS monitoring will work when app is in foreground/background but not terminated
    debugPrint('iOS background service running');
    return true;
  } catch (e) {
    debugPrint('Error in iOS background service: $e');
    return false;
  }
}