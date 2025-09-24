import 'package:flutter/material.dart';
import '../services/permission_service.dart';
import '../services/sms_monitoring_service.dart';
import '../services/background_sms_service.dart';
import '../services/notification_service.dart';
import '../utils/sms_parser_test_util.dart';
import '../models/transaction.dart';
import '../models/transaction_category.dart';
import '../models/account_type.dart';

class SmsMonitoringScreen extends StatefulWidget {
  const SmsMonitoringScreen({super.key});

  @override
  State<SmsMonitoringScreen> createState() => _SmsMonitoringScreenState();
}

class _SmsMonitoringScreenState extends State<SmsMonitoringScreen> {
  final _permissionService = PermissionService();
  final _smsService = SmsMonitoringService();
  final _backgroundService = BackgroundSmsService();
  
  bool _hasPermissions = false;
  bool _isMonitoring = false;
  bool _isServiceRunning = false;
  bool _isLoading = false;
  Map<String, String> _permissionDetails = {};

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    setState(() => _isLoading = true);
    
    try {
      final hasPermissions = await _permissionService.hasAllPermissions();
      final isMonitoring = _smsService.isMonitoring;
      final isServiceRunning = await _backgroundService.isServiceRunning();
      final permissionDetails = await _permissionService.getPermissionStatusDetails();
      
      setState(() {
        _hasPermissions = hasPermissions;
        _isMonitoring = isMonitoring;
        _isServiceRunning = isServiceRunning;
        _permissionDetails = permissionDetails;
      });
    } catch (e) {
      debugPrint('Error checking status: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _requestPermissions() async {
    setState(() => _isLoading = true);
    
    try {
      final granted = await _permissionService.requestAllPermissions();
      if (granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ All permissions granted!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Some permissions were denied'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    await _checkStatus();
  }

  Future<void> _toggleMonitoring() async {
    setState(() => _isLoading = true);
    
    try {
      if (_isMonitoring) {
        _smsService.stopMonitoring();
        await _backgroundService.stopService();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📱 SMS monitoring stopped'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        if (!_hasPermissions) {
          await _requestPermissions();
          if (!await _permissionService.hasAllPermissions()) {
            return;
          }
        }
        
        await _smsService.startMonitoring();
        await _backgroundService.startService();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🚀 SMS monitoring started!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    await _checkStatus();
  }

  Future<void> _runSmsParserTests() async {
    setState(() => _isLoading = true);
    
    try {
      final results = await SmsParserTestUtil.testAllSamples();
      final report = SmsParserTestUtil.generateTestReport(results);
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('SMS Parser Test Results'),
            content: SingleChildScrollView(
              child: Text(
                report,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Test error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testNotification() async {
    try {
      // Import and use notification service for demo
      final notificationService = NotificationService();
      await notificationService.initialize();
      
      // Create a demo transaction for notification test
      final demoTransaction = Transaction(
        id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        amount: 250.75,
        type: TransactionType.expense,
        category: TransactionCategory.defaultExpenseCategories.first,
        description: 'Demo: Swiggy Order - PhonePe',
        date: DateTime.now(),
        accountType: AccountType.personal,
        bankAccountId: 'demo_account',
        paymentPlatform: PaymentPlatform.upi,
        recipientOrPayer: 'Swiggy',
        notes: 'Demo notification test',
        tags: 'demo, test',
      );
      
      await notificationService.showTransactionNotification(demoTransaction);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🔔 Demo notification sent!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Demo error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _processDemoSms() async {
    setState(() => _isLoading = true);
    
    try {
      // Simulate processing a demo SMS
      const demoSms = 'Rs.750.00 debited from A/c **1234 at SWIGGY via PhonePe on 24SEP25. Avl Bal:Rs.15000.50';
      
      // Show demo processing dialog
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('📱 Processing Demo SMS'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SMS Content:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(demoSms, style: const TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 16),
                const Text('✅ Amount: ₹750.00'),
                const Text('✅ Merchant: SWIGGY'),
                const Text('✅ Type: Expense (Debit)'),
                const Text('✅ UPI App: PhonePe'),
                const Text('✅ Category: Food & Dining'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    border: Border.all(color: Colors.green),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '🎉 Transaction would be auto-created and notification sent!',
                    style: TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Demo error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Monitoring'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(),
                  const SizedBox(height: 16),
                  _buildControlsCard(),
                  const SizedBox(height: 16),
                  _buildPermissionsCard(),
                  const SizedBox(height: 16),
                  _buildInfoCard(),
                  const SizedBox(height: 16),
                  _buildDemoCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildStatusRow(
              'Permissions', 
              _hasPermissions ? 'Granted' : 'Required',
              _hasPermissions ? Colors.green : Colors.red,
              _hasPermissions ? Icons.check_circle : Icons.error,
            ),
            _buildStatusRow(
              'SMS Monitoring', 
              _isMonitoring ? 'Active' : 'Inactive',
              _isMonitoring ? Colors.green : Colors.grey,
              _isMonitoring ? Icons.sms : Icons.sms_failed,
            ),
            _buildStatusRow(
              'Background Service', 
              _isServiceRunning ? 'Running' : 'Stopped',
              _isServiceRunning ? Colors.green : Colors.grey,
              _isServiceRunning ? Icons.cloud_done : Icons.cloud_off,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildControlsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Controls',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _hasPermissions ? _toggleMonitoring : null,
                icon: Icon(_isMonitoring ? Icons.stop : Icons.play_arrow),
                label: Text(_isMonitoring ? 'Stop Monitoring' : 'Start Monitoring'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isMonitoring ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _requestPermissions,
                icon: const Icon(Icons.security),
                label: const Text('Request Permissions'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _checkStatus,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Status'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _runSmsParserTests,
                icon: const Icon(Icons.bug_report),
                label: const Text('Test SMS Parser'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Permission Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._permissionDetails.entries.map((entry) =>
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(
                      '${entry.key}:', 
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          color: entry.value.contains('granted') 
                              ? Colors.green 
                              : Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How it works',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              '📱 SMS Monitoring automatically detects bank transaction messages\n\n'
              '🤖 AI categorizes transactions based on merchant names\n\n'
              '💰 Automatically creates expense/income entries\n\n'
              '🔔 Shows push notifications for new transactions\n\n'
              '⚡ Works in background to keep tracking your expenses',
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                border: Border.all(color: Colors.amber),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ensure your bank sends SMS for transactions and this app has SMS permissions.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Demo & Testing',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _testNotification,
                icon: const Icon(Icons.notifications_active),
                label: const Text('Test Notification'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processDemoSms,
                icon: const Icon(Icons.message),
                label: const Text('Demo SMS Processing'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}