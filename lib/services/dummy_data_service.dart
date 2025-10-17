import 'package:uuid/uuid.dart';
import '../data/models/product.dart';
import '../data/models/invoice.dart';
import '../data/models/sale_item.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/invoice_repository.dart';

class DummyDataService {
  static const uuid = Uuid();

  // Generate dummy products
  static Future<void> generateDummyData(
    ProductRepository productRepo,
    InvoiceRepository invoiceRepo,
  ) async {
    // Check if data already exists
    final productCount = productRepo.getTotalProductsCount();
    print('📦 Current product count: $productCount');
    
    if (productCount > 0) {
      print('✅ Data already exists, skipping dummy data generation');
      return;
    }
    
    print('🔄 Generating dummy data...');

    // Create dummy products
    final products = [
      // Paints
      Product(
        id: uuid.v4(),
        name: 'دهان أبيض لامع / White Glossy Paint',
        category: 'دهانات / Paints',
        buyPrice: 80.0,
        sellPrice: 120.0,
        quantityInStock: 25,
        unit: 'جالون / Gallon',
        description: 'دهان أبيض لامع عالي الجودة / High quality white glossy paint',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'دهان أزرق / Blue Paint',
        category: 'دهانات / Paints',
        buyPrice: 90.0,
        sellPrice: 135.0,
        quantityInStock: 15,
        unit: 'جالون / Gallon',
        description: 'دهان أزرق سماوي / Sky blue paint',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'دهان بلاستيك / Plastic Paint',
        category: 'دهانات / Paints',
        buyPrice: 60.0,
        sellPrice: 95.0,
        quantityInStock: 30,
        unit: 'جالون / Gallon',
        description: 'دهان بلاستيك للحوائط / Plastic paint for walls',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'ورنيش شفاف / Clear Varnish',
        category: 'دهانات / Paints',
        buyPrice: 100.0,
        sellPrice: 150.0,
        quantityInStock: 3,
        unit: 'لتر / Liter',
        description: 'ورنيش شفاف للخشب / Clear varnish for wood',
        lowStockThreshold: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Hardware Tools
      Product(
        id: uuid.v4(),
        name: 'مفك براغي / Screwdriver Set',
        category: 'أدوات / Tools',
        buyPrice: 45.0,
        sellPrice: 75.0,
        quantityInStock: 20,
        unit: 'طقم / Set',
        description: 'طقم مفكات متعدد الأحجام / Multi-size screwdriver set',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'شاكوش / Hammer',
        category: 'أدوات / Tools',
        buyPrice: 30.0,
        sellPrice: 50.0,
        quantityInStock: 15,
        unit: 'قطعة / Piece',
        description: 'شاكوش حديد / Iron hammer',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'شريط قياس / Measuring Tape',
        category: 'أدوات / Tools',
        buyPrice: 15.0,
        sellPrice: 25.0,
        quantityInStock: 40,
        unit: 'قطعة / Piece',
        description: 'شريط قياس 5 متر / 5 meter measuring tape',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'منشار / Saw',
        category: 'أدوات / Tools',
        buyPrice: 50.0,
        sellPrice: 85.0,
        quantityInStock: 2,
        unit: 'قطعة / Piece',
        description: 'منشار يدوي / Hand saw',
        lowStockThreshold: 3,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Building Materials
      Product(
        id: uuid.v4(),
        name: 'أسمنت / Cement',
        category: 'مواد بناء / Building Materials',
        buyPrice: 70.0,
        sellPrice: 100.0,
        quantityInStock: 50,
        unit: 'قطعة / Piece',
        description: 'أسمنت بورتلاندي / Portland cement',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'طوب أحمر / Red Brick',
        category: 'مواد بناء / Building Materials',
        buyPrice: 2.5,
        sellPrice: 4.0,
        quantityInStock: 1000,
        unit: 'قطعة / Piece',
        description: 'طوب أحمر مفرغ / Hollow red brick',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Electrical
      Product(
        id: uuid.v4(),
        name: 'كابل كهرباء / Electric Cable',
        category: 'كهرباء / Electrical',
        buyPrice: 8.0,
        sellPrice: 12.0,
        quantityInStock: 200,
        unit: 'متر / Meter',
        description: 'كابل كهرباء 2.5 مم / 2.5mm electric cable',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'مفتاح كهرباء / Light Switch',
        category: 'كهرباء / Electrical',
        buyPrice: 10.0,
        sellPrice: 18.0,
        quantityInStock: 4,
        unit: 'قطعة / Piece',
        description: 'مفتاح كهرباء مزدوج / Double light switch',
        lowStockThreshold: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Product(
        id: uuid.v4(),
        name: 'لمبة LED / LED Bulb',
        category: 'كهرباء / Electrical',
        buyPrice: 15.0,
        sellPrice: 25.0,
        quantityInStock: 60,
        unit: 'قطعة / Piece',
        description: 'لمبة LED 12 وات / 12W LED bulb',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    // Add products to database
    for (var product in products) {
      await productRepo.addProduct(product);
    }

    // Create some dummy invoices
    final now = DateTime.now();
    
    // Invoice 1 - Today
    final invoice1Items = [
      SaleItem.fromProduct(
        productId: products[0].id,
        productName: products[0].name,
        quantity: 2,
        unitPrice: products[0].sellPrice,
        unit: products[0].unit,
      ),
      SaleItem.fromProduct(
        productId: products[4].id,
        productName: products[4].name,
        quantity: 1,
        unitPrice: products[4].sellPrice,
        unit: products[4].unit,
      ),
    ];

    final invoice1 = Invoice.create(
      id: uuid.v4(),
      invoiceNumber: invoiceRepo.generateInvoiceNumber(),
      dateTime: now,
      items: invoice1Items,
      customerName: 'أحمد محمد / Ahmed Mohamed',
      customerPhone: '01012345678',
    );

    await invoiceRepo.addInvoice(invoice1);
    await productRepo.reduceStock(products[0].id, 2);
    await productRepo.reduceStock(products[4].id, 1);

    // Invoice 2 - Yesterday
    final invoice2Items = [
      SaleItem.fromProduct(
        productId: products[2].id,
        productName: products[2].name,
        quantity: 3,
        unitPrice: products[2].sellPrice,
        unit: products[2].unit,
      ),
      SaleItem.fromProduct(
        productId: products[6].id,
        productName: products[6].name,
        quantity: 5,
        unitPrice: products[6].sellPrice,
        unit: products[6].unit,
      ),
      SaleItem.fromProduct(
        productId: products[12].id,
        productName: products[12].name,
        quantity: 10,
        unitPrice: products[12].sellPrice,
        unit: products[12].unit,
      ),
    ];

    final invoice2 = Invoice.create(
      id: uuid.v4(),
      invoiceNumber: invoiceRepo.generateInvoiceNumber(),
      dateTime: now.subtract(const Duration(days: 1)),
      items: invoice2Items,
      customerName: 'محمود علي / Mahmoud Ali',
      customerPhone: '01098765432',
    );

    await invoiceRepo.addInvoice(invoice2);
    await productRepo.reduceStock(products[2].id, 3);
    await productRepo.reduceStock(products[6].id, 5);
    await productRepo.reduceStock(products[12].id, 10);

    // Invoice 3 - 3 days ago
    final invoice3Items = [
      SaleItem.fromProduct(
        productId: products[8].id,
        productName: products[8].name,
        quantity: 5,
        unitPrice: products[8].sellPrice,
        unit: products[8].unit,
      ),
      SaleItem.fromProduct(
        productId: products[10].id,
        productName: products[10].name,
        quantity: 100,
        unitPrice: products[10].sellPrice,
        unit: products[10].unit,
      ),
    ];

    final invoice3 = Invoice.create(
      id: uuid.v4(),
      invoiceNumber: invoiceRepo.generateInvoiceNumber(),
      dateTime: now.subtract(const Duration(days: 3)),
      items: invoice3Items,
      customerName: 'سارة أحمد / Sara Ahmed',
    );

    await invoiceRepo.addInvoice(invoice3);
    await productRepo.reduceStock(products[8].id, 5);
    await productRepo.reduceStock(products[10].id, 100);
    
    print('✅ Dummy data generated successfully!');
    print('📦 Total products: ${productRepo.getTotalProductsCount()}');
    print('📄 Total invoices: ${invoiceRepo.getTotalSalesCount()}');
  }
}
