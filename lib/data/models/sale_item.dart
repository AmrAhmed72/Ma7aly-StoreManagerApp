import 'package:hive/hive.dart';

part 'sale_item.g.dart';

@HiveType(typeId: 2)
class SaleItem {
  @HiveField(0)
  String productId;

  @HiveField(1)
  String productName;

  @HiveField(2)
  int quantity;

  @HiveField(3)
  double unitPrice;

  @HiveField(4)
  double total;

  @HiveField(5)
  String unit;

  SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    required this.unit,
  });

  // Create sale item from product
  factory SaleItem.fromProduct({
    required String productId,
    required String productName,
    required int quantity,
    required double unitPrice,
    required String unit,
  }) {
    return SaleItem(
      productId: productId,
      productName: productName,
      quantity: quantity,
      unitPrice: unitPrice,
      total: quantity * unitPrice,
      unit: unit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'total': total,
      'unit': unit,
    };
  }

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      productId: json['productId'],
      productName: json['productName'],
      quantity: json['quantity'],
      unitPrice: json['unitPrice'].toDouble(),
      total: json['total'].toDouble(),
      unit: json['unit'],
    );
  }
}
