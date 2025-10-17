import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/providers.dart';
import '../widgets/stat_card.dart';
import '../widgets/low_stock_alert_card.dart';
import '../widgets/recent_sales_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final stats = ref.watch(dashboardStatsProvider);
    final lowStockProducts = ref.watch(lowStockProductsProvider);
    final todayInvoices = ref.watch(todayInvoicesProvider);
    final settings = ref.watch(settingsProvider);

    final currencySymbol = settings.when(
      data: (s) => s.currencySymbol,
      loading: () => 'ج.م',
      error: (_, __) => 'ج.م',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.dashboard),
        centerTitle: true,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productsProvider);
          ref.invalidate(invoicesProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: loc.totalProducts,
                      value: stats.totalProducts.toString(),
                      icon: Icons.inventory_2,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: loc.totalSales,
                      value: '${stats.totalSales.toStringAsFixed(0)} $currencySymbol',
                      icon: Icons.attach_money,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: loc.lowStockAlerts,
                      value: stats.lowStockCount.toString(),
                      icon: Icons.warning_amber,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: loc.translate('today_sales'),
                      value: '${stats.todaySalesValue.toStringAsFixed(0)} $currencySymbol',
                      icon: Icons.today,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Low Stock Alerts
              if (lowStockProducts.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.lowStockAlerts,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () {
                        // Navigate to products with filter
                      },
                      child: Text(loc.viewAll),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...lowStockProducts.take(3).map((product) {
                  return LowStockAlertCard(
                    product: product,
                    currencySymbol: currencySymbol,
                  );
                }),
                const SizedBox(height: 24),
              ],

              // Recent Sales
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.recentSales,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to invoices
                    },
                    child: Text(loc.viewAll),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (todayInvoices.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      loc.noInvoices,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ),
                )
              else
                ...todayInvoices.take(5).map((invoice) {
                  return RecentSalesCard(
                    invoice: invoice,
                    currencySymbol: currencySymbol,
                  );
                }),
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            onPressed: () {
              Navigator.pushNamed(context, '/add-product');
            },
            icon: const Icon(Icons.add),
            label: Text(loc.addProduct),
            heroTag: 'add_product',
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            onPressed: () {
              Navigator.pushNamed(context, '/new-sale');
            },
            icon: const Icon(Icons.point_of_sale),
            label: Text(loc.newSale),
            heroTag: 'new_sale',
            backgroundColor: Colors.green,
          ),
        ],
      ),
    );
  }
}
