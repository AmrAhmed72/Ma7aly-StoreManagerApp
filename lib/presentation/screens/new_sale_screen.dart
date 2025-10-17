import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/product.dart';
import '../../data/models/invoice.dart';
import '../../data/models/sale_item.dart';
import '../../providers/providers.dart';

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});

  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> {
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _notesController = TextEditingController();
  final List<SaleItem> _saleItems = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addItem() async {
    final productsAsync = ref.read(productsProvider);
    final products = productsAsync.when(
      data: (data) => data,
      loading: () => <Product>[],
      error: (_, __) => <Product>[],
    );

    if (products.isEmpty) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _ProductSelectionDialog(products: products),
    );

    if (result != null) {
      final product = result['product'] as Product;
      final quantity = result['quantity'] as int;

      if (product.quantityInStock < quantity) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).insufficientStock),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      setState(() {
        _saleItems.add(
          SaleItem.fromProduct(
            productId: product.id,
            productName: product.name,
            quantity: quantity,
            unitPrice: product.sellPrice,
            unit: product.unit,
          ),
        );
      });
    }
  }

  void _removeItem(int index) {
    setState(() {
      _saleItems.removeAt(index);
    });
  }

  double get _subtotal {
    return _saleItems.fold(0.0, (sum, item) => sum + item.total);
  }

  Future<void> _confirmSale() async {
    // Check if widget is still mounted
    if (!mounted) return;
    
    // Get localization before async operations
    final loc = AppLocalizations.of(context);
    
    if (_saleItems.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.translate('no_items')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final invoiceRepo = ref.read(invoiceRepositoryProvider);
      final productRepo = ref.read(productRepositoryProvider);
      final settingsAsync = ref.read(settingsProvider);

      final taxPercentage = settingsAsync.when(
        data: (s) => s.defaultTaxPercentage,
        loading: () => 0.0,
        error: (_, __) => 0.0,
      );

      // Create invoice
      final invoice = Invoice.create(
        id: const Uuid().v4(),
        invoiceNumber: invoiceRepo.generateInvoiceNumber(),
        dateTime: DateTime.now(),
        items: _saleItems,
        taxPercentage: taxPercentage,
        customerName: _customerNameController.text.trim().isEmpty
            ? null
            : _customerNameController.text.trim(),
        customerPhone: _customerPhoneController.text.trim().isEmpty
            ? null
            : _customerPhoneController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      // Save invoice
      await invoiceRepo.addInvoice(invoice);

      // Update stock for each item
      for (var item in _saleItems) {
        await productRepo.reduceStock(item.productId, item.quantity);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.saleCreated),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to invoice details
        Navigator.pop(context);
        // Optionally navigate to invoice screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${loc.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);

    final currencySymbol = settings.when(
      data: (s) => s.currencySymbol,
      loading: () => 'ج.م',
      error: (_, __) => 'ج.م',
    );

    final taxPercentage = settings.when(
      data: (s) => s.defaultTaxPercentage,
      loading: () => 0.0,
      error: (_, __) => 0.0,
    );

    final taxAmount = _subtotal * (taxPercentage / 100);
    final total = _subtotal + taxAmount;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.newSale),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Customer Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.translate('customer_info'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _customerNameController,
                          decoration: InputDecoration(
                            labelText: '${loc.customerName} (${loc.optional})',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _customerPhoneController,
                          decoration: InputDecoration(
                            labelText: '${loc.customerPhone} (${loc.optional})',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.phone),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Items Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.translate('items'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add),
                      label: Text(loc.addItem),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Items List
                if (_saleItems.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              loc.translate('no_items_added'),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...List.generate(_saleItems.length, (index) {
                    final item = _saleItems[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          item.productName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item.quantity} ${item.unit} × ${item.unitPrice.toStringAsFixed(2)} $currencySymbol',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${item.total.toStringAsFixed(2)} $currencySymbol',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeItem(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),

                // Notes
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: '${loc.notes} (${loc.optional})',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.note),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),

          // Total Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loc.subtotal),
                    Text(
                      '${_subtotal.toStringAsFixed(2)} $currencySymbol',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                if (taxPercentage > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${loc.tax} ($taxPercentage%)'),
                      Text(
                        '${taxAmount.toStringAsFixed(2)} $currencySymbol',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.total,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${total.toStringAsFixed(2)} $currencySymbol',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _confirmSale,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            loc.confirmSale,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductSelectionDialog extends ConsumerStatefulWidget {
  final List<Product> products;

  const _ProductSelectionDialog({required this.products});

  @override
  ConsumerState<_ProductSelectionDialog> createState() =>
      _ProductSelectionDialogState();
}

class _ProductSelectionDialogState
    extends ConsumerState<_ProductSelectionDialog> {
  Product? _selectedProduct;
  final _quantityController = TextEditingController(text: '1');
  final _searchController = TextEditingController();
  List<Product> _filteredProducts = [];

  @override
  void initState() {
    super.initState();
    _filteredProducts = widget.products;
    _searchController.addListener(_filterProducts);
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = widget.products
          .where((p) => p.name.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showProductBottomSheet() async {
    final selected = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.8,
            maxChildSize: 0.95,
            builder: (_, controller) {
              return StatefulBuilder(
                builder: (context, setModalState) {
                  void _filter(String value) {
                    final query = value.toLowerCase();
                    setModalState(() {
                      _filteredProducts = widget.products
                          .where((p) => p.name.toLowerCase().contains(query))
                          .toList();
                    });
                  }

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'ابحث عن منتج...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: _filter,
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: _filteredProducts.isEmpty
                              ? Center(
                            child: Text(
                              'لا توجد منتجات مطابقة',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          )
                              : ListView.builder(
                            controller: controller,
                            itemCount: _filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = _filteredProducts[index];
                              return ListTile(
                                title: Text(product.name),
                                subtitle: Text(
                                  '${product.quantityInStock} ${product.unit} • ${product.sellPrice.toStringAsFixed(2)}',
                                ),
                                onTap: () =>
                                    Navigator.pop(context, product),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedProduct = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);

    final currencySymbol = settings.when(
      data: (s) => s.currencySymbol,
      loading: () => 'ج.م',
      error: (_, __) => 'ج.م',
    );

    return AlertDialog(
      title: Text(loc.selectProducts),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ الزر اللي يفتح الـ Bottom Sheet
            InkWell(
              onTap: _showProductBottomSheet,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedProduct?.name ?? loc.productName,
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedProduct == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (_selectedProduct != null) ...[
              Text(
                '${loc.sellPrice}: ${_selectedProduct!.sellPrice.toStringAsFixed(2)} $currencySymbol',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
            ],

            TextField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: loc.quantity,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(loc.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (_selectedProduct != null &&
                _quantityController.text.isNotEmpty) {
              final quantity = int.tryParse(_quantityController.text) ?? 0;
              if (quantity > 0) {
                Navigator.pop(context, {
                  'product': _selectedProduct,
                  'quantity': quantity,
                });
              }
            }
          },
          child: Text(loc.add),
        ),
      ],
    );
  }
}


