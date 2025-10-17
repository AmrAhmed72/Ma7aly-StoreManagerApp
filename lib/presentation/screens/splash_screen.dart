import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/database_service.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/invoice_repository.dart';
import '../../services/dummy_data_service.dart';
import '../../services/preferences_service.dart';
import 'home_screen.dart';
import 'welcome_guide_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      print('🎬 Splash screen started...');
      
      // Verify boxes are open (should already be open from main.dart)
      print('🔍 Verifying boxes are open...');
      final boxesOpen = DatabaseService.areBoxesOpen();
      print('📦 Boxes open status: $boxesOpen');
      
      if (!boxesOpen) {
        throw Exception('Boxes are not open! Check main.dart initialization.');
      }

      // Generate dummy data if needed
      print('📦 Checking for dummy data...');
      final productRepo = ProductRepository();
      final invoiceRepo = InvoiceRepository();
      await DummyDataService.generateDummyData(productRepo, invoiceRepo);
      print('✅ Dummy data check complete');

      // Wait a bit for splash effect
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        // Check if this is first run using SharedPreferences
        final isFirstRun = await PreferencesService.isFirstRun();
        
        print('🏠 Navigating to ${isFirstRun ? 'welcome guide' : 'home'} screen...');
        print('📱 First run: $isFirstRun');
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => isFirstRun 
                ? const WelcomeGuideScreen()
                : const HomeScreen(),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('❌ Error in splash screen: $e');
      print('📍 Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue[900]!,
              Colors.blue[700]!,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.store,
                  size: 64,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 24),

              // App Name
              const Text(
                'Store Manager',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'مدير المتجر',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 48),

              // Loading Indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
