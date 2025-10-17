import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../data/models/invoice.dart';
import '../data/models/store_settings.dart';

class PdfService {
  // Generate PDF for invoice
  static Future<pw.Document> generateInvoicePdf(
    Invoice invoice,
    StoreSettings settings,
    bool isArabic,
  ) async {
    final pdf = pw.Document();

    // Load Arabic font ALWAYS (to support Arabic text even in English locale)
    pw.Font? arabicFont;
    pw.Font? arabicFontBold;
    
    try {
      // Try to load Cairo font from assets first
      try {
        final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
        final fontDataBold = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
        arabicFont = pw.Font.ttf(fontData);
        arabicFontBold = pw.Font.ttf(fontDataBold);
        print('✅ Loaded Arabic fonts from assets');
      } catch (assetError) {
        // Fallback to Google Fonts if assets not found
        print('⚠️ Could not load fonts from assets, trying Google Fonts...');
        arabicFont = await PdfGoogleFonts.cairoRegular();
        arabicFontBold = await PdfGoogleFonts.cairoBold();
        print('✅ Loaded Arabic fonts from Google Fonts');
      }
    } catch (e) {
      // Final fallback if both methods fail
      print('❌ Could not load Arabic fonts: $e');
      arabicFont = null;
      arabicFontBold = null;
    }

    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: pw.ThemeData.withFont(
          base: arabicFont,
          bold: arabicFontBold ?? arabicFont,
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: isArabic
                        ? pw.CrossAxisAlignment.end
                        : pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        settings.storeName,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (settings.storeAddress != null)
                        pw.Text(settings.storeAddress!),
                      if (settings.storePhone != null)
                        pw.Text(settings.storePhone!),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: isArabic
                        ? pw.CrossAxisAlignment.start
                        : pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        isArabic ? 'فاتورة' : 'INVOICE',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue900,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        '${isArabic ? 'رقم' : 'No'}: ${invoice.invoiceNumber}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                      pw.Text(
                        '${isArabic ? 'التاريخ' : 'Date'}: ${dateFormat.format(invoice.dateTime)}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 20),

              // Customer Info
              if (invoice.customerName != null || invoice.customerPhone != null)
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: isArabic
                        ? pw.CrossAxisAlignment.end
                        : pw.CrossAxisAlignment.start,
                    children: [
                      if (invoice.customerName != null)
                        pw.Text(
                          '${isArabic ? 'العميل' : 'Customer'}: ${invoice.customerName}',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      if (invoice.customerPhone != null)
                        pw.Text(
                          '${isArabic ? 'الهاتف' : 'Phone'}: ${invoice.customerPhone}',
                        ),
                    ],
                  ),
                ),
              pw.SizedBox(height: 20),

              // Items Table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  // Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.blue900,
                    ),
                    children: [
                      _buildTableCell(
                        isArabic ? 'المنتج' : 'Product',
                        isHeader: true,
                        isArabic: isArabic,
                      ),
                      _buildTableCell(
                        isArabic ? 'الكمية' : 'Qty',
                        isHeader: true,
                        isArabic: isArabic,
                      ),
                      _buildTableCell(
                        isArabic ? 'السعر' : 'Price',
                        isHeader: true,
                        isArabic: isArabic,
                      ),
                      _buildTableCell(
                        isArabic ? 'الإجمالي' : 'Total',
                        isHeader: true,
                        isArabic: isArabic,
                      ),
                    ],
                  ),
                  // Items
                  ...invoice.items.map((item) {
                    return pw.TableRow(
                      children: [
                        _buildTableCell(
                          '${item.productName} (${item.unit})',
                          isArabic: isArabic,
                        ),
                        _buildTableCell(
                          item.quantity.toString(),
                          isArabic: isArabic,
                        ),
                        _buildTableCell(
                          '${item.unitPrice.toStringAsFixed(2)} ${settings.currencySymbol}',
                          isArabic: isArabic,
                        ),
                        _buildTableCell(
                          '${item.total.toStringAsFixed(2)} ${settings.currencySymbol}',
                          isArabic: isArabic,
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
              pw.SizedBox(height: 20),

              // Totals
              pw.Align(
                alignment: isArabic
                    ? pw.Alignment.centerLeft
                    : pw.Alignment.centerRight,
                child: pw.Container(
                  width: 250,
                  child: pw.Column(
                    children: [
                      _buildTotalRow(
                        isArabic ? 'المجموع الفرعي' : 'Subtotal',
                        '${invoice.subtotal.toStringAsFixed(2)} ${settings.currencySymbol}',
                        isArabic,
                      ),
                      if (invoice.taxPercentage > 0) ...[
                        _buildTotalRow(
                          '${isArabic ? 'الضريبة' : 'Tax'} (${invoice.taxPercentage}%)',
                          '${invoice.taxAmount.toStringAsFixed(2)} ${settings.currencySymbol}',
                          isArabic,
                        ),
                      ],
                      pw.Divider(thickness: 2),
                      _buildTotalRow(
                        isArabic ? 'الإجمالي' : 'Total',
                        '${invoice.total.toStringAsFixed(2)} ${settings.currencySymbol}',
                        isArabic,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),

              // Notes
              if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
                pw.SizedBox(height: 20),
                pw.Text(
                  isArabic ? 'ملاحظات:' : 'Notes:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(invoice.notes!),
              ],

              pw.Spacer(),

              // Footer
              pw.Divider(),
              pw.Center(
                child: pw.Text(
                  isArabic ? 'شكراً لتعاملكم معنا' : 'Thank you for your business',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    required bool isArabic,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.white : PdfColors.black,
        ),
        textAlign: isArabic ? pw.TextAlign.right : pw.TextAlign.left,
      ),
    );
  }

  static pw.Widget _buildTotalRow(
    String label,
    String value,
    bool isArabic, {
    bool isBold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: isBold ? 16 : 12,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: isBold ? 16 : 12,
            ),
          ),
        ],
      ),
    );
  }

  // Print invoice
  static Future<void> printInvoice(
    Invoice invoice,
    StoreSettings settings,
    bool isArabic,
  ) async {
    final pdf = await generateInvoicePdf(invoice, settings, isArabic);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // Share invoice as PDF
  static Future<void> shareInvoice(
    Invoice invoice,
    StoreSettings settings,
    bool isArabic,
  ) async {
    final pdf = await generateInvoicePdf(invoice, settings, isArabic);
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'invoice_${invoice.invoiceNumber}.pdf',
    );
  }
}
