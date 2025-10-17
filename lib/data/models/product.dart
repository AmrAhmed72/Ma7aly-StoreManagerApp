import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String category;

  @HiveField(3)
  double buyPrice;

  @HiveField(4)
  double sellPrice;

  @HiveField(5)
  int quantityInStock;

  @HiveField(6)
  String unit; // liter, kg, piece, etc.

  @HiveField(7)
  String? description;

  @HiveField(8)
  String? imagePath;

  @HiveField(9)
  int lowStockThreshold;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.buyPrice,
    required this.sellPrice,
    required this.quantityInStock,
    required this.unit,
    this.description,
    this.imagePath,
    this.lowStockThreshold = 5,
    required this.createdAt,
    required this.updatedAt,
  });

  // Calculate profit per unit
  double get profitPerUnit => sellPrice - buyPrice;

  // Check if product is low on stock
  bool get isLowStock => quantityInStock <= lowStockThreshold;

  // Calculate total value in stock
  double get totalStockValue => quantityInStock * buyPrice;

  // Copy with method for updates
  Product copyWith({
    String? id,
    String? name,
    String? category,
    double? buyPrice,
    double? sellPrice,
    int? quantityInStock,
    String? unit,
    String? description,
    String? imagePath,
    int? lowStockThreshold,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      quantityInStock: quantityInStock ?? this.quantityInStock,
      unit: unit ?? this.unit,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
      'quantityInStock': quantityInStock,
      'unit': unit,
      'description': description,
      'imagePath': imagePath,
      'lowStockThreshold': lowStockThreshold,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      buyPrice: json['buyPrice'].toDouble(),
      sellPrice: json['sellPrice'].toDouble(),
      quantityInStock: json['quantityInStock'],
      unit: json['unit'],
      description: json['description'],
      imagePath: json['imagePath'],
      lowStockThreshold: json['lowStockThreshold'] ?? 5,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
