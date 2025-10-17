import 'dart:async';
import 'package:hive/hive.dart';
import '../models/store_settings.dart';
import '../services/database_service.dart';

class SettingsRepository {
  static const String settingsKey = 'store_settings';
  
  // Get box lazily to avoid initialization issues on Web
  Box<StoreSettings> get _box => DatabaseService.getSettingsBox();

  // Get settings
  StoreSettings getSettings() {
    return _box.get(settingsKey, defaultValue: StoreSettings())!;
  }

  // Save settings
  Future<void> saveSettings(StoreSettings settings) async {
    await _box.put(settingsKey, settings);
  }

  // Update specific setting
  Future<void> updateStoreName(String name) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(storeName: name));
  }

  Future<void> updateStoreAddress(String address) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(storeAddress: address));
  }

  Future<void> updateStorePhone(String phone) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(storePhone: phone));
  }

  Future<void> updateLogoPath(String path) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(logoPath: path));
  }

  Future<void> updateCurrency(String currency, String symbol) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(
      currency: currency,
      currencySymbol: symbol,
    ));
  }

  Future<void> updateLanguage(String language) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(language: language));
  }

  Future<void> updateTaxPercentage(double percentage) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(defaultTaxPercentage: percentage));
  }

  Future<void> updateLowStockThreshold(int threshold) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(lowStockThreshold: threshold));
  }

  // Watch settings (for real-time updates)
  Stream<StoreSettings> watchSettings() {
    // Create a stream controller
    final controller = StreamController<StoreSettings>();
    
    // Add initial data
    controller.add(getSettings());
    
    // Listen to box changes for this specific key
    final subscription = _box.watch(key: settingsKey).listen((event) {
      if (!controller.isClosed) {
        controller.add(getSettings());
      }
    });
    
    // Clean up when stream is cancelled
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    
    return controller.stream;
  }
}
