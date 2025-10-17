import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/product.dart';
import '../models/invoice.dart';
import '../models/sale_item.dart';
import '../models/store_settings.dart';

class DatabaseService {
  static const String productsBox = 'products';
  static const String invoicesBox = 'invoices';
  static const String settingsBox = 'settings';

  // Initialize Hive database
  static Future<void> init() async {
    try {
      print('🔧 Starting Hive initialization...');
      print('🌐 Platform: ${kIsWeb ? "Web" : "Mobile/Desktop"}');
      
      // Initialize Hive based on platform
      if (kIsWeb) {
        print('📱 Initializing Hive for Web (IndexedDB)...');
        await Hive.initFlutter();
      } else {
        print('📱 Initializing Hive for Mobile/Desktop...');
        await Hive.initFlutter();
      }
      print('✅ Hive initialized');

      // Register adapters (only once)
      print('📝 Registering adapters...');
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(ProductAdapter());
        print('  ✓ ProductAdapter registered (typeId: 0)');
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(InvoiceAdapter());
        print('  ✓ InvoiceAdapter registered (typeId: 1)');
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(SaleItemAdapter());
        print('  ✓ SaleItemAdapter registered (typeId: 2)');
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(StoreSettingsAdapter());
        print('  ✓ StoreSettingsAdapter registered (typeId: 3)');
      }
      print('✅ All adapters registered');

      // Open boxes
      print('📦 Opening boxes...');
      
      print('  Opening products box...');
      await Hive.openBox<Product>(productsBox);
      print('  ✓ Products box opened');
      
      print('  Opening invoices box...');
      await Hive.openBox<Invoice>(invoicesBox);
      print('  ✓ Invoices box opened');
      
      print('  Opening settings box...');
      await Hive.openBox<StoreSettings>(settingsBox);
      print('  ✓ Settings box opened');
      
      print('✅ All boxes opened successfully');
      
      // Initialize default settings if not exists
      print('🔧 Checking for default settings...');
      await _initializeDefaultSettings();
      print('✅ Default settings initialized');
      
    } catch (e, stackTrace) {
      print('❌ Error during Hive initialization: $e');
      print('📍 Stack trace: $stackTrace');
      rethrow;
    }
  }
  
  // Initialize default settings if they don't exist
  static Future<void> _initializeDefaultSettings() async {
    final box = getSettingsBox();
    const settingsKey = 'store_settings';
    
    if (!box.containsKey(settingsKey)) {
      print('📝 Creating default settings...');
      final defaultSettings = StoreSettings(
        storeName: 'متجري / My Store',
        storeAddress: null,
        storePhone: null,
        logoPath: null,
        currency: 'EGP',
        currencySymbol: 'ج.م',
        language: 'ar',
        defaultTaxPercentage: 14.0,
        lowStockThreshold: 5,
      );
      
      await box.put(settingsKey, defaultSettings);
      print('✅ Default settings created');
    } else {
      print('✓ Settings already exist');
    }
  }

  // Get boxes - with safety check
  static Box<Product> getProductsBox() {
    if (!Hive.isBoxOpen(productsBox)) {
      throw HiveError('Products box is not open. Call DatabaseService.init() first.');
    }
    return Hive.box<Product>(productsBox);
  }
  
  static Box<Invoice> getInvoicesBox() {
    if (!Hive.isBoxOpen(invoicesBox)) {
      throw HiveError('Invoices box is not open. Call DatabaseService.init() first.');
    }
    return Hive.box<Invoice>(invoicesBox);
  }
  
  static Box<StoreSettings> getSettingsBox() {
    if (!Hive.isBoxOpen(settingsBox)) {
      throw HiveError('Settings box is not open. Call DatabaseService.init() first.');
    }
    return Hive.box<StoreSettings>(settingsBox);
  }
  
  // Check if boxes are open
  static bool areBoxesOpen() {
    return Hive.isBoxOpen(productsBox) && 
           Hive.isBoxOpen(invoicesBox) && 
           Hive.isBoxOpen(settingsBox);
  }

  // Close all boxes
  static Future<void> close() async {
    await Hive.close();
  }

  // Clear all data (for testing or reset)
  static Future<void> clearAll() async {
    await getProductsBox().clear();
    await getInvoicesBox().clear();
    await getSettingsBox().clear();
  }
}
