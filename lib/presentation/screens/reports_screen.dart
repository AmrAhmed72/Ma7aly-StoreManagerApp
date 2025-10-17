import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/providers.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _selectedPeriod = 'today';

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final invoiceRepo = ref.watch(invoiceRepositoryProvider);
    final productsAsync = ref.watch(productsProvider);
    final settings = ref.watch(settingsProvider);

    final currencySymbol = settings.when(
      data: (s) => s.currencySymbol,
      loading: () => 'ج.م',
      error: (_, __) => 'ج.م',
    );

    // Get invoices based on selected period
    final invoices = _selectedPeriod == 'today'
        ? invoiceRepo.getTodayInvoices()
        : _selectedPeriod == 'week'
            ? invoiceRepo.getWeekInvoices()
            : invoiceRepo.getMonthInvoices();

    final totalRevenue = invoices.fold<double>(
      0.0,
      (sum, invoice) => sum + invoice.total,
    );

    final totalSales = invoices.length;

    // Calculate top products
    final productSales = <String, int>{};
    for (var invoice in invoices) {
      for (var item in invoice.items) {
        productSales[item.productName] =
            (productSales[item.productName] ?? 0) + item.quantity;
      }
    }

    final topProducts = productSales.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.reports),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Period Selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'today',
                  label: Text(loc.translate('today')),
                  icon: const Icon(Icons.today),
                ),
                ButtonSegment(
                  value: 'week',
                  label: Text(loc.translate('week')),
                  icon: const Icon(Icons.date_range),
                ),
                ButtonSegment(
                  value: 'month',
                  label: Text(loc.translate('month')),
                  icon: const Icon(Icons.calendar_month),
                ),
              ],
              selected: {_selectedPeriod},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _selectedPeriod = newSelection.first;
                });
              },
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(invoicesProvider);
                ref.invalidate(productsProvider);
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.attach_money,
                                  size: 40,
                                  color: Colors.green[700],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  loc.totalRevenue,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${totalRevenue.toStringAsFixed(2)} $currencySymbol',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: Colors.green[700],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.shopping_cart,
                                  size: 40,
                                  color: Colors.blue[700],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  loc.salesCount,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  totalSales.toString(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: Colors.blue[700],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Top Products
                  Text(
                    loc.topProducts,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (topProducts.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            loc.translate('no_data'),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    ...topProducts.take(10).map((entry) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.withOpacity(0.2),
                            child: Text(
                              '${topProducts.indexOf(entry) + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          title: Text(
                            entry.key,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${entry.value} ${loc.translate('sold')}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  const SizedBox(height: 24),

                  // Stock Summary
                  Text(
                    loc.stockSummary,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  productsAsync.when(
                    data: (products) {
                      final totalProducts = products.length;
                      final lowStockProducts =
                          products.where((p) => p.isLowStock).length;
                      final totalStockValue = products.fold<double>(
                        0.0,
                        (sum, p) => sum + p.totalStockValue,
                      );

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildStockRow(
                                loc.totalProducts,
                                totalProducts.toString(),
                                Icons.inventory_2,
                                Colors.blue,
                              ),
                              const Divider(height: 24),
                              _buildStockRow(
                                loc.lowStockAlerts,
                                lowStockProducts.toString(),
                                Icons.warning_amber,
                                Colors.orange,
                              ),
                              const Divider(height: 24),
                              _buildStockRow(
                                loc.translate('stock_value'),
                                '${totalStockValue.toStringAsFixed(2)} $currencySymbol',
                                Icons.monetization_on,
                                Colors.green,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, stack) => Center(
                      child: Text('${loc.error}: $error'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
