import 'package:hive/hive.dart';
import 'sale_item.dart';

part 'invoice.g.dart';

@HiveType(typeId: 1)
class Invoice extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String invoiceNumber;

  @HiveField(2)
  DateTime dateTime;

  @HiveField(3)
  List<SaleItem> items;

  @HiveField(4)
  double subtotal;

  @HiveField(5)
  double taxPercentage;

  @HiveField(6)
  double taxAmount;

  @HiveField(7)
  double total;

  @HiveField(8)
  String? customerName;

  @HiveField(9)
  String? customerPhone;

  @HiveField(10)
  String? notes;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.dateTime,
    required this.items,
    required this.subtotal,
    this.taxPercentage = 0.0,
    required this.taxAmount,
    required this.total,
    this.customerName,
    this.customerPhone,
    this.notes,
  });

  // Calculate totals from items
  static Invoice create({
    required String id,
    required String invoiceNumber,
    required DateTime dateTime,
    required List<SaleItem> items,
    double taxPercentage = 0.0,
    String? customerName,
    String? customerPhone,
    String? notes,
  }) {
    final subtotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.total,
    );
    final taxAmount = subtotal * (taxPercentage / 100);
    final total = subtotal + taxAmount;

    return Invoice(
      id: id,
      invoiceNumber: invoiceNumber,
      dateTime: dateTime,
      items: items,
      subtotal: subtotal,
      taxPercentage: taxPercentage,
      taxAmount: taxAmount,
      total: total,
      customerName: customerName,
      customerPhone: customerPhone,
      notes: notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'dateTime': dateTime.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'taxPercentage': taxPercentage,
      'taxAmount': taxAmount,
      'total': total,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'notes': notes,
    };
  }

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      invoiceNumber: json['invoiceNumber'],
      dateTime: DateTime.parse(json['dateTime']),
      items: (json['items'] as List)
          .map((item) => SaleItem.fromJson(item))
          .toList(),
      subtotal: json['subtotal'].toDouble(),
      taxPercentage: json['taxPercentage'].toDouble(),
      taxAmount: json['taxAmount'].toDouble(),
      total: json['total'].toDouble(),
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      notes: json['notes'],
    );
  }
}
