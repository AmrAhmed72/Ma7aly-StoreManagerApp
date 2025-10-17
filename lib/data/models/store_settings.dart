import 'package:hive/hive.dart';

part 'store_settings.g.dart';

@HiveType(typeId: 3)
class StoreSettings extends HiveObject {
  @HiveField(0)
  String storeName;

  @HiveField(1)
  String? storeAddress;

  @HiveField(2)
  String? storePhone;

  @HiveField(3)
  String? logoPath;

  @HiveField(4)
  String currency;

  @HiveField(5)
  String currencySymbol;

  @HiveField(6)
  String language; // 'en' or 'ar'

  @HiveField(7)
  double defaultTaxPercentage;

  @HiveField(8)
  int lowStockThreshold;

  StoreSettings({
    this.storeName = 'Store Manager',
    this.storeAddress,
    this.storePhone,
    this.logoPath,
    this.currency = 'EGP',
    this.currencySymbol = 'ج.م',
    this.language = 'ar',
    this.defaultTaxPercentage = 0.0,
    this.lowStockThreshold = 5,
  });

  StoreSettings copyWith({
    String? storeName,
    String? storeAddress,
    String? storePhone,
    String? logoPath,
    String? currency,
    String? currencySymbol,
    String? language,
    double? defaultTaxPercentage,
    int? lowStockThreshold,
  }) {
    return StoreSettings(
      storeName: storeName ?? this.storeName,
      storeAddress: storeAddress ?? this.storeAddress,
      storePhone: storePhone ?? this.storePhone,
      logoPath: logoPath ?? this.logoPath,
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      language: language ?? this.language,
      defaultTaxPercentage: defaultTaxPercentage ?? this.defaultTaxPercentage,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storeName': storeName,
      'storeAddress': storeAddress,
      'storePhone': storePhone,
      'logoPath': logoPath,
      'currency': currency,
      'currencySymbol': currencySymbol,
      'language': language,
      'defaultTaxPercentage': defaultTaxPercentage,
      'lowStockThreshold': lowStockThreshold,
    };
  }

  factory StoreSettings.fromJson(Map<String, dynamic> json) {
    return StoreSettings(
      storeName: json['storeName'] ?? 'Store Manager',
      storeAddress: json['storeAddress'],
      storePhone: json['storePhone'],
      logoPath: json['logoPath'],
      currency: json['currency'] ?? 'EGP',
      currencySymbol: json['currencySymbol'] ?? 'ج.م',
      language: json['language'] ?? 'ar',
      defaultTaxPercentage: json['defaultTaxPercentage']?.toDouble() ?? 0.0,
      lowStockThreshold: json['lowStockThreshold'] ?? 5,
    );
  }
}
