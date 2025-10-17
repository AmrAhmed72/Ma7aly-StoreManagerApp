import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/invoice_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/models/product.dart';
import '../data/models/invoice.dart';
import '../data/models/store_settings.dart';

// Repository Providers
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return InvoiceRepository();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

// Products Provider
final productsProvider = StreamProvider<List<Product>>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return repository.watchProducts();
});

// Low Stock Products Provider
final lowStockProductsProvider = Provider<List<Product>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.when(
    data: (products) => products.where((p) => p.isLowStock).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Product Categories Provider
final productCategoriesProvider = Provider<List<String>>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getAllCategories();
});

// Invoices Provider
final invoicesProvider = StreamProvider<List<Invoice>>((ref) {
  final repository = ref.watch(invoiceRepositoryProvider);
  return repository.watchInvoices();
});

// Settings Provider
final settingsProvider = StreamProvider<StoreSettings>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.watchSettings();
});

// Locale Provider
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final settings = ref.watch(settingsProvider);
  final initialLocale = settings.when(
    data: (s) => Locale(s.language),
    loading: () => const Locale('ar'),
    error: (_, __) => const Locale('ar'),
  );
  return LocaleNotifier(initialLocale);
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(Locale initialLocale) : super(initialLocale);

  void setLocale(Locale locale) {
    state = locale;
  }

  void toggleLocale() {
    state = state.languageCode == 'en' ? const Locale('ar') : const Locale('en');
  }
}

// Dashboard Statistics Provider
final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final invoicesAsync = ref.watch(invoicesProvider);
  final productRepository = ref.watch(productRepositoryProvider);
  final invoiceRepository = ref.watch(invoiceRepositoryProvider);

  final products = productsAsync.when(
    data: (data) => data,
    loading: () => <Product>[],
    error: (_, __) => <Product>[],
  );

  final invoices = invoicesAsync.when(
    data: (data) => data,
    loading: () => <Invoice>[],
    error: (_, __) => <Invoice>[],
  );

  return DashboardStats(
    totalProducts: products.length,
    totalSales: invoiceRepository.getTotalSalesValue(),
    lowStockCount: products.where((p) => p.isLowStock).length,
    todaySalesCount: invoiceRepository.getTodayInvoices().length,
    todaySalesValue: invoiceRepository.getTodayInvoices().fold<double>(
          0.0,
          (sum, invoice) => sum + invoice.total,
        ),
  );
});

class DashboardStats {
  final int totalProducts;
  final double totalSales;
  final int lowStockCount;
  final int todaySalesCount;
  final double todaySalesValue;

  DashboardStats({
    required this.totalProducts,
    required this.totalSales,
    required this.lowStockCount,
    required this.todaySalesCount,
    required this.todaySalesValue,
  });
}

// Search Query Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Filtered Products Provider
final filteredProductsProvider = Provider<List<Product>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  return productsAsync.when(
    data: (products) {
      if (searchQuery.isEmpty) {
        return products;
      }
      final query = searchQuery.toLowerCase();
      return products
          .where((p) =>
              p.name.toLowerCase().contains(query) ||
              p.category.toLowerCase().contains(query))
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Filtered Invoices Provider
final filteredInvoicesProvider = Provider<List<Invoice>>((ref) {
  final invoicesAsync = ref.watch(invoicesProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  return invoicesAsync.when(
    data: (invoices) {
      if (searchQuery.isEmpty) {
        return invoices;
      }
      final query = searchQuery.toLowerCase();
      return invoices
          .where((i) =>
              i.invoiceNumber.toLowerCase().contains(query) ||
              (i.customerName?.toLowerCase().contains(query) ?? false))
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Today Invoices Provider - Auto-updates when invoices change
final todayInvoicesProvider = Provider<List<Invoice>>((ref) {
  final invoicesAsync = ref.watch(invoicesProvider);
  final invoiceRepository = ref.watch(invoiceRepositoryProvider);
  
  return invoicesAsync.when(
    data: (invoices) {
      // Get today's invoices from repository
      return invoiceRepository.getTodayInvoices()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // Most recent first
    },
    loading: () => invoiceRepository.getTodayInvoices()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime)),
    error: (_, __) => [],
  );
});
