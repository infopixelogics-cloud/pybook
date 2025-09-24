import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'services/permission_service.dart';
import 'services/background_sms_service.dart';
import 'providers/bank_account_provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/main_screen.dart';

/// PyBook - Personal and Corporate Expense Tracker
/// 
/// Main application entry point for Pydart Inteli Corp Pvt Ltd
/// Features Material Design 3, comprehensive expense tracking,
/// account management, and analytics
void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize database service
    await DatabaseService.instance.initialize();
    print('PyBook database initialized successfully');

    // Initialize notification service
    await NotificationService().initialize();
    print('PyBook notification service initialized');

    // Initialize background SMS service
    await BackgroundSmsService().initializeService();
    print('PyBook background SMS service initialized');

  } catch (e) {
    print('Failed to initialize PyBook services: $e');
  }

  runApp(const PyBookApp());
}

/// Main PyBook Application Widget
/// 
/// Sets up Material Design 3 theming, providers, and navigation
class PyBookApp extends StatelessWidget {
  const PyBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Bank Account Provider for managing accounts and balances
        ChangeNotifierProvider(
          create: (context) => BankAccountProvider()..initialize(),
        ),
        
        // Transaction Provider for managing transactions and analytics
        ChangeNotifierProvider(
          create: (context) => TransactionProvider()..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'PyBook - Expense Tracker',
        debugShowCheckedModeBanner: false,
        
        // Material Design 3 Theming
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system, // Follow system theme
        
        // App Metadata
        home: const SplashScreen(),
        
        // Route configuration (can be expanded later)
        routes: {
          '/main': (context) => const MainScreen(),
        },
        
        // Error handling
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0), // Prevent text scaling issues
            ),
            child: child!,
          );
        },
      ),
    );
  }
}

/// Splash Screen with PyBook branding
/// 
/// Shows app logo and handles initial setup
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Setup animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));

    // Start animation and navigate after completion
    _startSplashSequence();
  }

  void _startSplashSequence() async {
    // Start animations
    _animationController.forward();
    
    // Wait for animation to complete
    await Future.delayed(const Duration(milliseconds: 2500));
    
    // Navigate to main screen
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/main');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // App Icon
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 120,
                          height: 120,
                          color: Colors.black,
                          padding: const EdgeInsets.all(16),
                          child: Image.asset(
                            'assets/pybook-w.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // App Name
                    Text(
                      'PyBook',
                      style: AppTheme.headlineLarge.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Tagline
                    Text(
                      'Smart Expense Tracking',
                      style: AppTheme.titleMedium.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Company Name
                    Text(
                      'Pydart Inteli Corp Pvt Ltd',
                      style: AppTheme.bodySmall.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                    
                    const SizedBox(height: 48),
                    
                    // Loading Indicator
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.primary.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
