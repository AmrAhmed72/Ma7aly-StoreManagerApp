import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Bottom Navigation
      'dashboard': 'Dashboard',
      'products': 'Products',
      'sales': 'Sales',
      'invoices': 'Invoices',
      'reports': 'Reports',
      'settings': 'Settings',

      // Dashboard
      'total_products': 'Total Products',
      'total_sales': 'Total Sales',
      'low_stock_alerts': 'Low Stock Alerts',
      'quick_actions': 'Quick Actions',
      'add_product': 'Add Product',
      'new_sale': 'New Sale',
      'recent_sales': 'Recent Sales',
      'view_all': 'View All',

      // Products
      'product_name': 'Product Name',
      'category': 'Category',
      'buy_price': 'Buy Price',
      'sell_price': 'Sell Price',
      'quantity': 'Quantity',
      'unit': 'Unit',
      'description': 'Description',
      'image': 'Image',
      'low_stock_threshold': 'Low Stock Threshold',
      'edit_product': 'Edit Product',
      'delete_product': 'Delete Product',
      'search_products': 'Search Products',
      'no_products': 'No products found',
      'product_added': 'Product added successfully',
      'product_updated': 'Product updated successfully',
      'product_deleted': 'Product deleted successfully',

      // Sales
      'create_sale': 'Create Sale',
      'select_products': 'Select Products',
      'add_item': 'Add Item',
      'customer_name': 'Customer Name',
      'customer_phone': 'Customer Phone',
      'notes': 'Notes',
      'subtotal': 'Subtotal',
      'tax': 'Tax',
      'total': 'Total',
      'confirm_sale': 'Confirm Sale',
      'sale_created': 'Sale created successfully',
      'insufficient_stock': 'Insufficient stock',
      'unit_price': 'Unit Price',
      'item_total': 'Item Total',

      // Invoices
      'invoice_number': 'Invoice Number',
      'date': 'Date',
      'customer': 'Customer',
      'amount': 'Amount',
      'print_invoice': 'Print Invoice',
      'share_invoice': 'Share Invoice',
      'view_invoice': 'View Invoice',
      'invoice_details': 'Invoice Details',
      'search_invoices': 'Search Invoices',
      'no_invoices': 'No invoices found',

      // Reports
      'daily_report': 'Daily Report',
      'weekly_report': 'Weekly Report',
      'monthly_report': 'Monthly Report',
      'total_revenue': 'Total Revenue',
      'total_profit': 'Total Profit',
      'top_products': 'Top Products',
      'stock_summary': 'Stock Summary',
      'sales_count': 'Sales Count',

      // Settings
      'store_info': 'Store Information',
      'store_name': 'Store Name',
      'store_address': 'Store Address',
      'store_phone': 'Store Phone',
      'store_logo': 'Store Logo',
      'currency': 'Currency',
      'language': 'Language',
      'tax_percentage': 'Tax Percentage',
      'backup_restore': 'Backup & Restore',
      'export_data': 'Export Data',
      'import_data': 'Import Data',
      'settings_saved': 'Settings saved successfully',

      // Common
      'save': 'Save',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'edit': 'Edit',
      'add': 'Add',
      'search': 'Search',
      'filter': 'Filter',
      'yes': 'Yes',
      'no': 'No',
      'ok': 'OK',
      'error': 'Error',
      'success': 'Success',
      'confirm': 'Confirm',
      'confirm_delete': 'Are you sure you want to delete?',
      'required_field': 'This field is required',
      'invalid_input': 'Invalid input',
      'select': 'Select',
      'optional': 'Optional',
      'piece': 'Piece',
      'liter': 'Liter',
      'kg': 'Kilogram',
      'meter': 'Meter',
      'box': 'Box',
      'gallon': 'Gallon',
      'all': 'All',
      'today': 'Today',
      'week': 'Week',
      'month': 'Month',
      'today_sales': 'Today\'s Sales',
      'items': 'Items',
      'no_items_added': 'No items added yet',
      'customer_info': 'Customer Information',
      'no_data': 'No data available',
      'sold': 'Sold',
      'stock_value': 'Stock Value',
      'app_settings': 'App Settings',
      'export_description': 'Export all data to JSON file',
      'import_description': 'Import data from JSON file',
      'feature_coming_soon': 'Feature coming soon',
      'data_exported': 'Data exported successfully',
      'delete_invoice': 'Delete Invoice',
      'delete_invoice_confirm': 'Are you sure you want to delete this invoice? This action cannot be undone.',
      'invoice_deleted': 'Invoice deleted successfully',
      'store_name_required': 'Store name is required',
      'tax_required': 'Tax percentage is required',
      'threshold_required': 'Low stock threshold is required',
      'clear_all_data': 'Clear All Data',
      'clear_all_data_description': 'Delete all products and invoices',
      'clear_all_data_confirm': 'Are you sure you want to delete all products and invoices? This action cannot be undone!',
      'clearing_data': 'Clearing data...',
      'data_cleared_successfully': 'All data cleared successfully',
    },
    'ar': {
      // Bottom Navigation
      'dashboard': 'لوحة التحكم',
      'products': 'المنتجات',
      'sales': 'المبيعات',
      'invoices': 'الفواتير',
      'reports': 'التقارير',
      'settings': 'الإعدادات',

      // Dashboard
      'total_products': 'إجمالي المنتجات',
      'total_sales': 'إجمالي المبيعات',
      'low_stock_alerts': 'تنبيهات المخزون المنخفض',
      'quick_actions': 'إجراءات سريعة',
      'add_product': 'إضافة منتج',
      'new_sale': 'عملية بيع جديدة',
      'recent_sales': 'المبيعات الأخيرة',
      'view_all': 'عرض الكل',

      // Products
      'product_name': 'اسم المنتج',
      'category': 'الفئة',
      'buy_price': 'سعر الشراء',
      'sell_price': 'سعر البيع',
      'quantity': 'الكمية',
      'unit': 'الوحدة',
      'description': 'الوصف',
      'image': 'الصورة',
      'low_stock_threshold': 'حد المخزون المنخفض',
      'edit_product': 'تعديل المنتج',
      'delete_product': 'حذف المنتج',
      'search_products': 'بحث عن المنتجات',
      'no_products': 'لا توجد منتجات',
      'product_added': 'تم إضافة المنتج بنجاح',
      'product_updated': 'تم تحديث المنتج بنجاح',
      'product_deleted': 'تم حذف المنتج بنجاح',

      // Sales
      'create_sale': 'إنشاء عملية بيع',
      'select_products': 'اختر المنتجات',
      'add_item': 'إضافة عنصر',
      'customer_name': 'اسم العميل',
      'customer_phone': 'هاتف العميل',
      'notes': 'ملاحظات',
      'subtotal': 'المجموع الفرعي',
      'tax': 'الضريبة',
      'total': 'الإجمالي',
      'confirm_sale': 'تأكيد البيع',
      'sale_created': 'تم إنشاء عملية البيع بنجاح',
      'insufficient_stock': 'المخزون غير كافٍ',
      'unit_price': 'سعر الوحدة',
      'item_total': 'إجمالي العنصر',

      // Invoices
      'invoice_number': 'رقم الفاتورة',
      'date': 'التاريخ',
      'customer': 'العميل',
      'amount': 'المبلغ',
      'print_invoice': 'طباعة الفاتورة',
      'share_invoice': 'مشاركة الفاتورة',
      'view_invoice': 'عرض الفاتورة',
      'invoice_details': 'تفاصيل الفاتورة',
      'search_invoices': 'بحث في الفواتير',
      'no_invoices': 'لا توجد فواتير',

      // Reports
      'daily_report': 'تقرير يومي',
      'weekly_report': 'تقرير أسبوعي',
      'monthly_report': 'تقرير شهري',
      'total_revenue': 'إجمالي الإيرادات',
      'total_profit': 'إجمالي الربح',
      'top_products': 'المنتجات الأكثر مبيعاً',
      'stock_summary': 'ملخص المخزون',
      'sales_count': 'عدد المبيعات',

      // Settings
      'store_info': 'معلومات المتجر',
      'store_name': 'اسم المتجر',
      'store_address': 'عنوان المتجر',
      'store_phone': 'هاتف المتجر',
      'store_logo': 'شعار المتجر',
      'currency': 'العملة',
      'language': 'اللغة',
      'tax_percentage': 'نسبة الضريبة',
      'backup_restore': 'النسخ الاحتياطي والاستعادة',
      'export_data': 'تصدير البيانات',
      'import_data': 'استيراد البيانات',
      'settings_saved': 'تم حفظ الإعدادات بنجاح',

      // Common
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'delete': 'حذف',
      'edit': 'تعديل',
      'add': 'إضافة',
      'search': 'بحث',
      'filter': 'تصفية',
      'yes': 'نعم',
      'no': 'لا',
      'ok': 'موافق',
      'error': 'خطأ',
      'success': 'نجاح',
      'confirm': 'تأكيد',
      'confirm_delete': 'هل أنت متأكد من الحذف؟',
      'required_field': 'هذا الحقل مطلوب',
      'invalid_input': 'إدخال غير صحيح',
      'select': 'اختر',
      'optional': 'اختياري',
      'piece': 'قطعة',
      'liter': 'لتر',
      'kg': 'كيلوجرام',
      'meter': 'متر',
      'box': 'صندوق',
      'gallon': 'جالون',
      'all': 'الكل',
      'today': 'اليوم',
      'week': 'الأسبوع',
      'month': 'الشهر',
      'today_sales': 'مبيعات اليوم',
      'items': 'العناصر',
      'no_items_added': 'لم تتم إضافة عناصر بعد',
      'customer_info': 'معلومات العميل',
      'no_data': 'لا توجد بيانات متاحة',
      'sold': 'مباع',
      'stock_value': 'قيمة المخزون',
      'app_settings': 'إعدادات التطبيق',
      'export_description': 'تصدير جميع البيانات إلى ملف JSON',
      'import_description': 'استيراد البيانات من ملف JSON',
      'feature_coming_soon': 'الميزة قادمة قريباً',
      'data_exported': 'تم تصدير البيانات بنجاح',
      'delete_invoice': 'حذف الفاتورة',
      'delete_invoice_confirm': 'هل أنت متأكد من حذف هذه الفاتورة؟ لا يمكن التراجع عن هذا الإجراء.',
      'invoice_deleted': 'تم حذف الفاتورة بنجاح',
      'store_name_required': 'اسم المتجر مطلوب',
      'tax_required': 'نسبة الضريبة مطلوبة',
      'threshold_required': 'حد المخزون المنخفض مطلوب',
      'clear_all_data': 'مسح جميع البيانات',
      'clear_all_data_description': 'حذف جميع المنتجات والفواتير',
      'clear_all_data_confirm': 'هل أنت متأكد من حذف جميع المنتجات والفواتير؟ لا يمكن التراجع عن هذا الإجراء!',
      'clearing_data': 'جاري مسح البيانات...',
      'data_cleared_successfully': 'تم مسح جميع البيانات بنجاح',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  String get dashboard => translate('dashboard');
  String get products => translate('products');
  String get sales => translate('sales');
  String get invoices => translate('invoices');
  String get reports => translate('reports');
  String get settings => translate('settings');
  String get totalProducts => translate('total_products');
  String get totalSales => translate('total_sales');
  String get lowStockAlerts => translate('low_stock_alerts');
  String get quickActions => translate('quick_actions');
  String get addProduct => translate('add_product');
  String get newSale => translate('new_sale');
  String get recentSales => translate('recent_sales');
  String get viewAll => translate('view_all');
  String get productName => translate('product_name');
  String get category => translate('category');
  String get buyPrice => translate('buy_price');
  String get sellPrice => translate('sell_price');
  String get quantity => translate('quantity');
  String get unit => translate('unit');
  String get description => translate('description');
  String get image => translate('image');
  String get lowStockThreshold => translate('low_stock_threshold');
  String get editProduct => translate('edit_product');
  String get deleteProduct => translate('delete_product');
  String get searchProducts => translate('search_products');
  String get noProducts => translate('no_products');
  String get productAdded => translate('product_added');
  String get productUpdated => translate('product_updated');
  String get productDeleted => translate('product_deleted');
  String get createSale => translate('create_sale');
  String get selectProducts => translate('select_products');
  String get addItem => translate('add_item');
  String get customerName => translate('customer_name');
  String get customerPhone => translate('customer_phone');
  String get notes => translate('notes');
  String get subtotal => translate('subtotal');
  String get tax => translate('tax');
  String get total => translate('total');
  String get confirmSale => translate('confirm_sale');
  String get saleCreated => translate('sale_created');
  String get insufficientStock => translate('insufficient_stock');
  String get unitPrice => translate('unit_price');
  String get itemTotal => translate('item_total');
  String get invoiceNumber => translate('invoice_number');
  String get date => translate('date');
  String get customer => translate('customer');
  String get amount => translate('amount');
  String get printInvoice => translate('print_invoice');
  String get shareInvoice => translate('share_invoice');
  String get viewInvoice => translate('view_invoice');
  String get invoiceDetails => translate('invoice_details');
  String get searchInvoices => translate('search_invoices');
  String get noInvoices => translate('no_invoices');
  String get dailyReport => translate('daily_report');
  String get weeklyReport => translate('weekly_report');
  String get monthlyReport => translate('monthly_report');
  String get totalRevenue => translate('total_revenue');
  String get totalProfit => translate('total_profit');
  String get topProducts => translate('top_products');
  String get stockSummary => translate('stock_summary');
  String get salesCount => translate('sales_count');
  String get storeInfo => translate('store_info');
  String get storeName => translate('store_name');
  String get storeAddress => translate('store_address');
  String get storePhone => translate('store_phone');
  String get storeLogo => translate('store_logo');
  String get currency => translate('currency');
  String get language => translate('language');
  String get taxPercentage => translate('tax_percentage');
  String get backupRestore => translate('backup_restore');
  String get exportData => translate('export_data');
  String get importData => translate('import_data');
  String get settingsSaved => translate('settings_saved');
  String get save => translate('save');
  String get cancel => translate('cancel');
  String get delete => translate('delete');
  String get edit => translate('edit');
  String get add => translate('add');
  String get search => translate('search');
  String get deleteInvoice => translate('delete_invoice');
  String get filter => translate('filter');
  String get yes => translate('yes');
  String get no => translate('no');
  String get ok => translate('ok');
  String get error => translate('error');
  String get success => translate('success');
  String get confirm => translate('confirm');
  String get confirmDelete => translate('confirm_delete');
  String get requiredField => translate('required_field');
  String get invalidInput => translate('invalid_input');
  String get select => translate('select');
  String get optional => translate('optional');
  String get piece => translate('piece');
  String get liter => translate('liter');
  String get kg => translate('kg');
  String get meter => translate('meter');
  String get box => translate('box');
  String get gallon => translate('gallon');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
