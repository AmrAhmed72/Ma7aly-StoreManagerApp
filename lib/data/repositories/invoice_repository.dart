import 'dart:async';
import 'package:hive/hive.dart';
import '../models/invoice.dart';
import '../services/database_service.dart';

class InvoiceRepository {
  // Get box lazily to avoid initialization issues on Web
  Box<Invoice> get _box => DatabaseService.getInvoicesBox();

  // Get all invoices
  List<Invoice> getAllInvoices() {
    final invoices = _box.values.toList();
    // Sort by date (newest first)
    invoices.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return invoices;
  }

  // Get invoice by ID
  Invoice? getInvoiceById(String id) {
    return _box.get(id);
  }

  // Get invoice by invoice number
  Invoice? getInvoiceByNumber(String invoiceNumber) {
    return _box.values.firstWhere(
      (invoice) => invoice.invoiceNumber == invoiceNumber,
      orElse: () => throw Exception('Invoice not found'),
    );
  }

  // Add new invoice
  Future<void> addInvoice(Invoice invoice) async {
    await _box.put(invoice.id, invoice);
  }

  // Delete invoice
  Future<void> deleteInvoice(String id) async {
    await _box.delete(id);
  }

  // Get invoices by date range
  List<Invoice> getInvoicesByDateRange(DateTime start, DateTime end) {
    return _box.values
        .where((invoice) =>
            invoice.dateTime.isAfter(start) && invoice.dateTime.isBefore(end))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // Get invoices by customer name
  List<Invoice> getInvoicesByCustomer(String customerName) {
    return _box.values
        .where((invoice) =>
            invoice.customerName != null &&
            invoice.customerName!.toLowerCase().contains(customerName.toLowerCase()))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // Search invoices
  List<Invoice> searchInvoices(String query) {
    final lowerQuery = query.toLowerCase();
    return _box.values
        .where((invoice) =>
            invoice.invoiceNumber.toLowerCase().contains(lowerQuery) ||
            (invoice.customerName?.toLowerCase().contains(lowerQuery) ?? false))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // Get total sales count
  int getTotalSalesCount() {
    return _box.length;
  }

  // Get total sales value
  double getTotalSalesValue() {
    return _box.values.fold<double>(
      0.0,
      (sum, invoice) => sum + invoice.total,
    );
  }

  // Get total sales value for date range
  double getTotalSalesValueForRange(DateTime start, DateTime end) {
    return getInvoicesByDateRange(start, end).fold<double>(
      0.0,
      (sum, invoice) => sum + invoice.total,
    );
  }

  // Get total profit (requires product buy prices)
  double getTotalProfit() {
    return _box.values.fold<double>(
      0.0,
      (sum, invoice) => sum + (invoice.total - invoice.taxAmount),
    );
  }

  // Generate next invoice number
  String generateInvoiceNumber() {
    final now = DateTime.now();
    final count = _box.length + 1;
    return 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${count.toString().padLeft(4, '0')}';
  }

  // Get today's invoices
  List<Invoice> getTodayInvoices() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getInvoicesByDateRange(startOfDay, endOfDay);
  }

  // Get this week's invoices
  List<Invoice> getWeekInvoices() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfDay = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return getInvoicesByDateRange(startOfDay, now);
  }

  // Get this month's invoices
  List<Invoice> getMonthInvoices() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return getInvoicesByDateRange(startOfMonth, now);
  }

  // Watch invoices (for real-time updates)
  Stream<List<Invoice>> watchInvoices() {
    // Create a stream controller
    final controller = StreamController<List<Invoice>>();
    
    // Add initial data
    controller.add(getAllInvoices());
    
    // Listen to box changes
    final subscription = _box.watch().listen((event) {
      if (!controller.isClosed) {
        controller.add(getAllInvoices());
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
