import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/models/supplier.dart';
import 'package:amenities_supplier/models/supplier_models.dart';
import 'package:amenities_supplier/providers/product_catalog_provider.dart';
import 'package:amenities_supplier/providers/supplier_profile_provider.dart';
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:geolocator/geolocator.dart'; // For real geolocation, though still mocked for now

/// Product Catalog Screen
class ProductCatalogScreen extends ConsumerStatefulWidget {
  final String locationId;
  final String locationName;
  final String supplierCategory; // Pass supplier's main category

  const ProductCatalogScreen({
    super.key,
    required this.locationId,
    required this.locationName,
    required this.supplierCategory,
  });

  @override
  _ProductCatalogScreenState createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends ConsumerState<ProductCatalogScreen> {
  late AutoDisposeStateNotifierProvider<ProductCatalogNotifier, AsyncValue<List<ProductCatalogItem>>> _currentProductCatalogProvider;

  @override
  void initState() {
    super.initState();
    _currentProductCatalogProvider = productCatalogProvider(widget.locationId);
    // Fetch the catalog when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(_currentProductCatalogProvider.notifier).fetchProductCatalog();
    });
  }

  Future<void> _showAddItemDialog(BuildContext context, String category) async {
    return showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AddEditProductDialog(
          category: category,
          onSave: (item) async {
            await ref.read(_currentProductCatalogProvider.notifier).addCatalogItem(item, widget.locationId);
            Navigator.of(dialogContext).pop();
          },
        );
      },
    );
  }

  Future<void> _showEditItemDialog(BuildContext context, ProductCatalogItem item, String category) async {
    return showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AddEditProductDialog(
          category: category,
          productToEdit: item,
          onSave: (updatedItem) async {
            await ref.read(_currentProductCatalogProvider.notifier).updateCatalogItem(updatedItem, widget.locationId, item.itemId);
            Navigator.of(dialogContext).pop();
          },
        );
      },
    );
  }

  Future<void> _deleteItem(String itemId) async {
    final translations = AppLocalizations.of(context)!;
    final confirm = await CustomDialogs.showConfirmationDialog(
      context: context,
      title: translations.confirmDeletion,
      content: translations.confirmDeleteItem,
    );
    if (confirm) {
      await ref.read(_currentProductCatalogProvider.notifier).deleteCatalogItem(itemId, widget.locationId);
    }
  }

  Widget _buildItemCard(ProductCatalogItem item) {
    final translations = AppLocalizations.of(context)!;
    String details = '';

    switch (widget.supplierCategory) {
      case 'Clean Water Services':
        details = 'Price: \$${item.pricePerLiter?.toStringAsFixed(2)}/liter';
        break;
      case 'Gas Supply and Refill':
        if (item.type == 'cylinder') {
          details = '${item.brand} ${item.size}: New \$${item.newPrice?.toStringAsFixed(2)}, Refill \$${item.refillPrice?.toStringAsFixed(2)}, Empty: \$${item.emptyCylinderPrice?.toStringAsFixed(2)}';
        } else if (item.type == 'accessory') {
          details = '${item.name}: \$${item.price?.toStringAsFixed(2)}';
        }
        break;
      case 'Drinking Water':
        details = '${item.size}: New \$${item.newPrice?.toStringAsFixed(2)}, Refill \$${item.refillPrice?.toStringAsFixed(2)}, Empty: \$${item.emptyBottlePrice?.toStringAsFixed(2)}';
        break;
      case 'Garbage Disposal':
        if (item.type == 'collection') {
          details = 'Collection: Base \$${item.basePrice?.toStringAsFixed(2)} (inc. ${item.bagsIncluded} bags), Add. bag \$${item.additionalBagPrice?.toStringAsFixed(2)}';
        } else if (item.type == 'bags_only') {
          details = 'Bags Only: \$${item.pricePerBag?.toStringAsFixed(2)}/bag';
        }
        break;
      case 'Toilet/Latrine/Septic Tank Emptying':
        details = 'Price per trip: \$${item.pricePerTrip?.toStringAsFixed(2)}';
        break;
      default:
        details = 'No specific pricing details for this category/item type.';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.type.replaceAll('_', ' ').toTitleCase(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(details, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditItemDialog(context, item, widget.supplierCategory),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteItem(item.itemId),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final catalogState = ref.watch(_currentProductCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.locationName} Catalog', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'Amenity: ${widget.supplierCategory}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            Expanded(
              child: catalogState.when(
                data: (items) {
                  if (items.isEmpty) {
                    return Center(
                      child: Text('No items in this location\'s catalog. Add some!', style: Theme.of(context).textTheme.bodyMedium),
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _buildItemCard(items[index]);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(child: Text('Error: $e')),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text('Add New Item'),
                onPressed: () => _showAddItemDialog(context, widget.supplierCategory),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog for adding or editing a product catalog item.
class AddEditProductDialog extends StatefulWidget {
  final String category;
  final ProductCatalogItem? productToEdit;
  final Function(ProductCatalogItem) onSave;

  const AddEditProductDialog({
    super.key,
    required this.category,
    this.productToEdit,
    required this.onSave,
  });

  @override
  State<AddEditProductDialog> createState() => _AddEditProductDialogState();
}

class _AddEditProductDialogState extends State<AddEditProductDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedType;
  TextEditingController _nameController = TextEditingController();
  TextEditingController _brandController = TextEditingController();
  TextEditingController _sizeController = TextEditingController();
  TextEditingController _priceController = TextEditingController(); // For accessory price
  TextEditingController _newPriceController = TextEditingController();
  TextEditingController _refillPriceController = TextEditingController();
  TextEditingController _emptyCylinderPriceController = TextEditingController();
  TextEditingController _emptyBottlePriceController = TextEditingController();
  TextEditingController _pricePerLiterController = TextEditingController();
  TextEditingController _pricePerTripController = TextEditingController();
  TextEditingController _basePriceController = TextEditingController();
  TextEditingController _bagsIncludedController = TextEditingController();
  TextEditingController _additionalBagPriceController = TextEditingController();
  TextEditingController _pricePerBagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.productToEdit != null) {
      _selectedType = widget.productToEdit!.type;
      _nameController.text = widget.productToEdit!.name ?? '';
      _brandController.text = widget.productToEdit!.brand ?? '';
      _sizeController.text = widget.productToEdit!.size ?? '';
      _priceController.text = widget.productToEdit!.price?.toString() ?? '';
      _newPriceController.text = widget.productToEdit!.newPrice?.toString() ?? '';
      _refillPriceController.text = widget.productToEdit!.refillPrice?.toString() ?? '';
      _emptyCylinderPriceController.text = widget.productToEdit!.emptyCylinderPrice?.toString() ?? '';
      _emptyBottlePriceController.text = widget.productToEdit!.emptyBottlePrice?.toString() ?? '';
      _pricePerLiterController.text = widget.productToEdit!.pricePerLiter?.toString() ?? '';
      _pricePerTripController.text = widget.productToEdit!.pricePerTrip?.toString() ?? '';
      _basePriceController.text = widget.productToEdit!.basePrice?.toString() ?? '';
      _bagsIncludedController.text = widget.productToEdit!.bagsIncluded?.toString() ?? '';
      _additionalBagPriceController.text = widget.productToEdit!.additionalBagPrice?.toString() ?? '';
      _pricePerBagController.text = widget.productToEdit!.pricePerBag?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _sizeController.dispose();
    _priceController.dispose();
    _newPriceController.dispose();
    _refillPriceController.dispose();
    _emptyCylinderPriceController.dispose();
    _emptyBottlePriceController.dispose();
    _pricePerLiterController.dispose();
    _pricePerTripController.dispose();
    _basePriceController.dispose();
    _bagsIncludedController.dispose();
    _additionalBagPriceController.dispose();
    _pricePerBagController.dispose();
    super.dispose();
  }

  List<DropdownMenuItem<String>> _buildTypeDropdownItems() {
    // For Clean Water and Septic Tank, no dropdown needed, fixed type
    if (widget.category == 'Clean Water Services') {
      return [const DropdownMenuItem(value: 'bulk_water', child: Text('Bulk Water'))];
    } else if (widget.category == 'Toilet/Latrine/Septic Tank Emptying') {
      return [const DropdownMenuItem(value: 'emptying_trip', child: Text('Emptying Trip'))];
    }

    // For other categories, provide type selection
    switch (widget.category) {
      case 'Gas Supply and Refill':
        return [
          const DropdownMenuItem(value: 'cylinder', child: Text('Cylinder')),
          const DropdownMenuItem(value: 'accessory', child: Text('Accessory')),
        ];
      case 'Drinking Water':
        return [const DropdownMenuItem(value: 'bottle', child: Text('Bottle'))];
      case 'Garbage Disposal':
        return [
          const DropdownMenuItem(value: 'collection', child: Text('Collection Service')),
          const DropdownMenuItem(value: 'bags_only', child: Text('Bags Only')),
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;

    // Auto-set selected type for specific categories
    if (widget.category == 'Clean Water Services' && _selectedType == null) {
      _selectedType = 'bulk_water';
    } else if (widget.category == 'Toilet/Latrine/Septic Tank Emptying' && _selectedType == null) {
      _selectedType = 'emptying_trip';
    }

    return AlertDialog(
      title: Text(widget.productToEdit == null ? 'Add New Item' : 'Edit Item'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.category != 'Clean Water Services' && widget.category != 'Toilet/Latrine/Septic Tank Emptying')
                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: InputDecoration(labelText: 'Item Type'),
                  items: _buildTypeDropdownItems(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value;
                      // Clear other controllers when type changes
                      _nameController.clear();
                      _brandController.clear();
                      _sizeController.clear();
                      _priceController.clear();
                      _newPriceController.clear();
                      _refillPriceController.clear();
                      _emptyCylinderPriceController.clear();
                      _emptyBottlePriceController.clear();
                      _pricePerLiterController.clear();
                      _pricePerTripController.clear();
                      _basePriceController.clear();
                      _bagsIncludedController.clear();
                      _additionalBagPriceController.clear();
                      _pricePerBagController.clear();
                    });
                  },
                  validator: (value) => value == null ? 'Please select an item type' : null,
                ),
              const SizedBox(height: 16),
              if (_selectedType == 'bulk_water')
                TextFormField(
                  controller: _pricePerLiterController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Price Per Liter'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'cylinder' || _selectedType == 'bottle') ...[
                TextFormField(
                  controller: _newPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'New Item Price'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _refillPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Refill Price'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              ],
              if (_selectedType == 'cylinder')
                TextFormField(
                  controller: _emptyCylinderPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Empty Cylinder Price'), // Specific label
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'bottle')
                TextFormField(
                  controller: _emptyBottlePriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Empty Bottle Price'), // Specific label
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'cylinder')
                TextFormField(
                  controller: _brandController,
                  decoration: InputDecoration(labelText: 'Brand'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'cylinder' || _selectedType == 'bottle')
                TextFormField(
                  controller: _sizeController,
                  decoration: InputDecoration(labelText: 'Size (e.g., 14kg, 20L)'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'accessory')
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: 'Accessory Name'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'accessory')
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Price'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'collection') ...[
                TextFormField(
                  controller: _basePriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Base Price (e.g., for 3 bags)'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _bagsIncludedController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Bags Included in Base Price'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _additionalBagPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Additional Bag Price'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              ],
              if (_selectedType == 'bags_only')
                TextFormField(
                  controller: _pricePerBagController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Price Per Bag'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              if (_selectedType == 'emptying_trip')
                TextFormField(
                  controller: _pricePerTripController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Price Per Trip'),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
            ].where((widget) => widget != null).toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(translations.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              ProductCatalogItem newItem;
              try {
                switch (_selectedType) {
                  case 'bulk_water':
                    newItem = ProductCatalogItem(
                      itemId: widget.productToEdit?.itemId,
                      type: _selectedType!,
                      name: 'Bulk Water',
                      pricePerLiter: double.parse(_pricePerLiterController.text),
                    );
                    break;
                  case 'cylinder':
                    newItem = ProductCatalogItem(
                      itemId: widget.productToEdit?.itemId,
                      type: _selectedType!,
                      brand: _brandController.text,
                      size: _sizeController.text,
                      newPrice: double.parse(_newPriceController.text),
                      refillPrice: double.parse(_refillPriceController.text),
                      emptyCylinderPrice: double.parse(_emptyCylinderPriceController.text),
                    );
                    break;
                  case 'bottle':
                    newItem = ProductCatalogItem(
                      itemId: widget.productToEdit?.itemId,
                      type: _selectedType!,
                      size: _sizeController.text,
                      newPrice: double.parse(_newPriceController.text),
                      refillPrice: double.parse(_refillPriceController.text),
                      emptyBottlePrice: double.parse(_emptyBottlePriceController.text),
                    );
                    break;
                  case 'collection':
                    newItem = ProductCatalogItem(
                      itemId: widget.productToEdit?.itemId,
                      type: _selectedType!,
                      basePrice: double.parse(_basePriceController.text),
                      bagsIncluded: int.parse(_bagsIncludedController.text),
                      additionalBagPrice: double.parse(_additionalBagPriceController.text),
                    );
                    break;
                  case 'bags_only':
                    newItem = ProductCatalogItem(
                      itemId: widget.productToEdit?.itemId,
                      type: _selectedType!,
                      pricePerBag: double.parse(_pricePerBagController.text),
                    );
                    break;
                  case 'emptying_trip':
                    newItem = ProductCatalogItem(
                      itemId: widget.productToEdit?.itemId,
                      type: _selectedType!,
                      pricePerTrip: double.parse(_pricePerTripController.text),
                    );
                    break;
                  case 'accessory':
                    newItem = ProductCatalogItem(
                      itemId: widget.productToEdit?.itemId,
                      type: _selectedType!,
                      name: _nameController.text,
                      price: double.parse(_priceController.text),
                    );
                    break;
                  default:
                    throw 'Invalid item type selected';
                }
                widget.onSave(newItem);
              } catch (e) {
                CustomDialogs.showErrorDialog(
                  context: context,
                  title: translations.error,
                  content: 'Invalid input. Please check your values. Error: $e',
                );
              }
            }
          },
          child: Text(translations.save),
        ),
      ],
    );
  }
}

extension StringExtension on String {
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '').join(' ');
  }
}
