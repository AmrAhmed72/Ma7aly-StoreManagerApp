import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';
import '../../services/preferences_service.dart';
import 'home_screen.dart';

class WelcomeGuideScreen extends StatelessWidget {
  const WelcomeGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue[900]!,
              Colors.blue[700]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Welcome Icon
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.store,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),

                // Welcome Title
                Text(
                  isArabic ? 'مرحباً بك!' : 'Welcome!',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Welcome Message
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        isArabic
                            ? 'شكراً لاستخدام تطبيق إدارة المتجر'
                            : 'Thank you for using Store Manager',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      
                      // Steps
                      _buildStep(
                        1,
                        isArabic ? 'اذهب إلى الإعدادات' : 'Go to Settings',
                        Icons.settings,
                      ),
                      const SizedBox(height: 12),
                      _buildStep(
                        2,
                        isArabic ? 'أدخل اسم متجرك' : 'Enter your store name',
                        Icons.store_outlined,
                      ),
                      const SizedBox(height: 12),
                      _buildStep(
                        3,
                        isArabic ? 'اختر اللغة والعملة' : 'Choose language & currency',
                        Icons.language,
                      ),
                      const SizedBox(height: 12),
                      _buildStep(
                        4,
                        isArabic ? 'ابدأ بإضافة المنتجات' : 'Start adding products',
                        Icons.inventory_2_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Buttons
                Column(
                  children: [
                    // Go to Settings Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          // Mark first run as complete
                          await PreferencesService.setFirstRunComplete();
                          
                          if (context.mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const HomeScreen(initialTab: 4),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.settings, size: 24),
                        label: Text(
                          isArabic ? 'اذهب إلى الإعدادات' : 'Go to Settings',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.blue[900],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Skip Button
                    TextButton(
                      onPressed: () async {
                        // Mark first run as complete
                        await PreferencesService.setFirstRunComplete();
                        
                        if (context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HomeScreen(),
                            ),
                          );
                        }
                      },
                      child: Text(
                        isArabic ? 'تخطي (يمكنك الإعداد لاحقاً)' : 'Skip (Setup later)',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(int number, String text, IconData icon) {
    return Row(
      children: [
        // Number Circle
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(
                color: Colors.blue[900],
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        
        // Icon
        Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(width: 8),
        
        // Text
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}
