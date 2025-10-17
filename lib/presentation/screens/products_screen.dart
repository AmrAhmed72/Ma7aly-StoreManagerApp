import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/providers.dart';
import '../widgets/product_card.dart';
import 'add_edit_product_screen.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final productsAsync = ref.watch(productsProvider);
    final categories = ref.watch(productCategoriesProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final settings = ref.watch(settingsProvider);

    final currencySymbol = settings.when(
      data: (s) => s.currencySymbol,
      loading: () => 'ج.م',
      error: (_, __) => 'ج.م',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.products),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddEditProductScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: loc.searchProducts,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).state = value;
              },
            ),
          ),

          // Category Filter
          if (categories.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  FilterChip(
                    label: Text(loc.translate('all')),
                    selected: selectedCategory == null,
                    onSelected: (selected) {
                      setState(() {
                        selectedCategory = null;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  ...categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category),
                        selected: selectedCategory == category,
                        onSelected: (selected) {
                          setState(() {
                            selectedCategory = selected ? category : null;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          const SizedBox(height: 8),

          // Products List
          Expanded(
            child: productsAsync.when(
              data: (products) {
                // Apply category filter
                var filteredProducts = products;
                if (selectedCategory != null) {
                  filteredProducts = products
                      .where((p) => p.category == selectedCategory)
                      .toList();
                }

                // Apply search filter
                if (searchQuery.isNotEmpty) {
                  final query = searchQuery.toLowerCase();
                  filteredProducts = filteredProducts
                      .where((p) =>
                          p.name.toLowerCase().contains(query) ||
                          p.category.toLowerCase().contains(query))
                      .toList();
                }

                if (filteredProducts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          loc.noProducts,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(productsProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return ProductCard(
                        product: product,
                        currencySymbol: currencySymbol,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddEditProductScreen(
                                product: product,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('${loc.error}: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
