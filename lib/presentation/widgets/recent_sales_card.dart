import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/invoice.dart';

class RecentSalesCard extends StatelessWidget {
  final Invoice invoice;
  final String currencySymbol;

  const RecentSalesCard({
    super.key,
    required this.invoice,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.withOpacity(0.2),
          child: const Icon(Icons.receipt_long, color: Colors.green),
        ),
        title: Text(
          invoice.invoiceNumber,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          invoice.customerName ?? '${invoice.items.length} items',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${invoice.total.toStringAsFixed(2)} $currencySymbol',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green,
              ),
            ),
            Text(
              dateFormat.format(invoice.dateTime),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: () {
          // Navigate to invoice details
        },
      ),
    );
  }
}
