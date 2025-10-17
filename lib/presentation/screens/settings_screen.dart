import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/ui_helpers.dart';
import '../../data/models/store_settings.dart';
import '../../providers/providers.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/invoice_repository.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _storeNameController = TextEditingController();
  final _storeAddressController = TextEditingController();
  final _storePhoneController = TextEditingController();
  final _taxPercentageController = TextEditingController();
  final _lowStockThresholdController = TextEditingController();

  String _selectedCurrency = 'EGP';
  String _selectedLanguage = 'ar';
  String? _logoPath;
  bool _isLoading = false;

  final Map<String, String> _currencies = {
    'EGP': 'ج.م',
    'USD': '\$',
    'EUR': '€',
    'SAR': 'ر.س',
    'AED': 'د.إ',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadSettings();
    });
  }

  void _loadSettings() {
    final settingsAsync = ref.read(settingsProvider);
    settingsAsync.when(
      data: (settings) {
        if (!mounted) return;
        _storeNameController.text = settings.storeName;
        _storeAddressController.text = settings.storeAddress ?? '';
        _storePhoneController.text = settings.storePhone ?? '';
        _taxPercentageController.text =
            settings.defaultTaxPercentage.toString();
        _lowStockThresholdController.text =
            settings.lowStockThreshold.toString();
        _selectedCurrency = settings.currency;
        _selectedLanguage = settings.language;
        _logoPath = settings.logoPath;
        if (mounted) setState(() {});
      },
      loading: () {},
      error: (_, __) {},
    );
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _storeAddressController.dispose();
    _storePhoneController.dispose();
    _taxPercentageController.dispose();
    _lowStockThresholdController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null && mounted) {
      setState(() {
        _logoPath = pickedFile.path;
      });
    }
  }

  Future<void> _saveSettings() async {
    if (!mounted) return;
    final loc = AppLocalizations.of(context);

    if (_storeNameController.text.trim().isEmpty) {
      if (!mounted) return;
      UIHelpers.showErrorSnackBar(context, loc.translate('store_name_required'));
      return;
    }

    if (_taxPercentageController.text.trim().isEmpty) {
      if (!mounted) return;
      UIHelpers.showErrorSnackBar(context, loc.translate('tax_required'));
      return;
    }

    if (_lowStockThresholdController.text.trim().isEmpty) {
      if (!mounted) return;
      UIHelpers.showErrorSnackBar(context, loc.translate('threshold_required'));
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final settingsRepo = ref.read(settingsRepositoryProvider);
      final localeNotifier = ref.read(localeProvider.notifier);

      final settings = StoreSettings(
        storeName: _storeNameController.text.trim(),
        storeAddress: _storeAddressController.text.trim().isEmpty
            ? null
            : _storeAddressController.text.trim(),
        storePhone: _storePhoneController.text.trim().isEmpty
            ? null
            : _storePhoneController.text.trim(),
        logoPath: _logoPath,
        currency: _selectedCurrency,
        currencySymbol: _currencies[_selectedCurrency]!,
        language: _selectedLanguage,
        defaultTaxPercentage:
        double.tryParse(_taxPercentageController.text) ?? 0.0,
        lowStockThreshold:
        int.tryParse(_lowStockThresholdController.text) ?? 5,
      );

      await settingsRepo.saveSettings(settings);

      if (!mounted) return;

      ref.invalidate(settingsProvider);
      UIHelpers.showSuccessSnackBar(context, loc.settingsSaved);

      // Delay to show snackbar before locale change
      await Future.delayed(const Duration(milliseconds: 500));

     // if (!mounted) return;
     // localeNotifier.setLocale(Locale(_selectedLanguage));
    } catch (e) {
      if (mounted) {
        UIHelpers.showErrorSnackBar(context, '${loc.error}: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _exportData() async {
    if (!mounted) return;
    final loc = AppLocalizations.of(context);

    try {
      final productRepo = ref.read(productRepositoryProvider);
      final invoiceRepo = ref.read(invoiceRepositoryProvider);
      final settingsRepo = ref.read(settingsRepositoryProvider);

      final products = productRepo.getAllProducts();
      final invoices = invoiceRepo.getAllInvoices();
      final settings = settingsRepo.getSettings();

      final data = {
        'products': products.map((p) => p.toJson()).toList(),
        'invoices': invoices.map((i) => i.toJson()).toList(),
        'settings': settings.toJson(),
        'exportDate': DateTime.now().toIso8601String(),
      };

      jsonEncode(data);

      if (mounted) {
        UIHelpers.showSuccessSnackBar(
            context, loc.translate('data_exported'));
      }
    } catch (e) {
      if (mounted) {
        UIHelpers.showErrorSnackBar(context, '${loc.error}: $e');
      }
    }
  }

  Future<void> _clearAllData() async {
    if (!mounted) return;
    final loc = AppLocalizations.of(context);
    
    // Show confirmation dialog
    final confirmed = await UIHelpers.showConfirmDialog(
      context,
      title: loc.translate('clear_all_data'),
      message: loc.translate('clear_all_data_confirm'),
      confirmText: loc.delete,
      cancelText: loc.cancel,
      confirmColor: Colors.red,
    );

    if (confirmed != true) return;

    try {
      // Show loading
      if (mounted) {
        UIHelpers.showLoadingDialog(context, message: loc.translate('clearing_data'));
      }

      final productRepo = ref.read(productRepositoryProvider);
      final invoiceRepo = ref.read(invoiceRepositoryProvider);

      // Delete all products
      final products = productRepo.getAllProducts();
      for (var product in products) {
        await productRepo.deleteProduct(product.id);
      }

      // Delete all invoices
      final invoices = invoiceRepo.getAllInvoices();
      for (var invoice in invoices) {
        await invoiceRepo.deleteInvoice(invoice.id);
      }

      // Hide loading
      if (mounted) {
        UIHelpers.hideLoadingDialog(context);
      }

      // Invalidate providers to refresh UI
      ref.invalidate(productsProvider);
      ref.invalidate(invoicesProvider);

      if (mounted) {
        UIHelpers.showSuccessSnackBar(
          context,
          loc.translate('data_cleared_successfully'),
        );
      }
    } catch (e) {
      // Hide loading
      if (mounted) {
        UIHelpers.hideLoadingDialog(context);
      }
      
      if (mounted) {
        UIHelpers.showErrorSnackBar(context, '${loc.error}: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.settings),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            loc.storeInfo,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Center(
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                GestureDetector(
                  onTap: _pickLogo,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: _logoPath != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_logoPath!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.store, size: 40, color: Colors.grey[600]),
                              const SizedBox(height: 8),
                              Text(loc.storeLogo, style: TextStyle(color: Colors.grey[600])),
                            ],
                          );
                        },
                      ),
                    )
                        : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.store, size: 40, color: Colors.grey[600]),
                        const SizedBox(height: 8),
                        Text(loc.storeLogo, style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                ),
                if (_logoPath != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _logoPath = null;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          TextField(
            controller: _storeNameController,
            decoration: InputDecoration(
              labelText: loc.storeName,
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.store),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _storeAddressController,
            decoration: InputDecoration(
              labelText: '${loc.storeAddress} (${loc.optional})',
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.location_on),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _storePhoneController,
            decoration: InputDecoration(
              labelText: '${loc.storePhone} (${loc.optional})',
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.phone),
            ),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 24),

          Text(
            loc.translate('app_settings'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _selectedCurrency,
            decoration: InputDecoration(
              labelText: loc.currency,
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.monetization_on),
            ),
            items: _currencies.entries.map((entry) {
              return DropdownMenuItem(
                value: entry.key,
                child: Text('${entry.key} (${entry.value})'),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null && mounted) {
                setState(() {
                  _selectedCurrency = value;
                });
              }
            },
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _selectedLanguage,
            decoration: InputDecoration(
              labelText: loc.language,
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.language),
            ),
            items: const [
              DropdownMenuItem(
                value: 'ar',
                child: Text('العربية (Arabic)'),
              ),
              DropdownMenuItem(
                value: 'en',
                child: Text('English (الإنجليزية)'),
              ),
            ],
            onChanged: (value) {
              if (value != null && mounted) {
                setState(() {
                  _selectedLanguage = value;
                });
              }
            },
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _taxPercentageController,
            decoration: InputDecoration(
              labelText: loc.taxPercentage,
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.percent),
              suffixText: '%',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _lowStockThresholdController,
            decoration: InputDecoration(
              labelText: loc.lowStockThreshold,
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.warning_amber),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
          const SizedBox(height: 24),

          Text(
            loc.backupRestore,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading:
                  const Icon(Icons.upload_file, color: Colors.blue),
                  title: Text(loc.exportData),
                  subtitle:
                  Text(loc.translate('export_description')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _exportData,
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                  const Icon(Icons.download, color: Colors.green),
                  title: Text(loc.importData),
                  subtitle:
                  Text(loc.translate('import_description')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              loc.translate('feature_coming_soon')),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                  const Icon(Icons.delete_sweep, color: Colors.red),
                  title: Text(loc.translate('clear_all_data')),
                  subtitle:
                  Text(loc.translate('clear_all_data_description')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _clearAllData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _isLoading ? null : _saveSettings,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : Text(
              loc.save,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
