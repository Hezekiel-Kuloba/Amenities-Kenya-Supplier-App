import 'package:amenities_supplier/providers/locale_provider.dart';
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:amenities_supplier/services/preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Existing Supplier model
import 'package:amenities_supplier/models/order.dart'; // Existing Order model
import 'package:amenities_supplier/models/supplier_models.dart'; // New Supplier-specific models
import 'package:amenities_supplier/services/mock_supplier_auth_service.dart';
import 'package:amenities_supplier/services/mock_supplier_data_service.dart';
import 'package:amenities_supplier/services/mock_supplier_order_service.dart';

// Product Catalog Provider - now depends on selected location
final productCatalogProvider = StateNotifierProvider.family.autoDispose<ProductCatalogNotifier, AsyncValue<List<ProductCatalogItem>>, String>((ref, locationId) {
  final currentSupplierId = ref.watch(supplierAuthProvider.select((supplier) => supplier?.supplierId));
  return ProductCatalogNotifier(ref.read(mockSupplierDataServiceProvider), currentSupplierId, locationId);
});

class ProductCatalogNotifier extends StateNotifier<AsyncValue<List<ProductCatalogItem>>> {
  final MockSupplierDataService _supplierDataService;
  final String? _supplierId;
  final String _locationId;

  ProductCatalogNotifier(this._supplierDataService, this._supplierId, this._locationId) : super(const AsyncValue.loading()) {
    if (_supplierId != null) {
      fetchProductCatalog();
    } else {
      state = AsyncValue.error('No supplier logged in to load catalog', StackTrace.current);
    }
  }

  /// Fetches the product catalog for the specified location.
  Future<void> fetchProductCatalog() async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier ID available to fetch catalog', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final catalog = await _supplierDataService.getProductCatalog( _locationId);
      state = AsyncValue.data(catalog);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Adds a new item to the product catalog of the specified location.
  Future<void> addCatalogItem(ProductCatalogItem product, String locationId) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to add item', StackTrace.current);
      return;
    }
    try {
      await _supplierDataService.addProductCatalogItem(
        locationId: locationId,
        product: product.toJson(), // Required to convert ProductCatalogItem to Map<String, dynamic>
      );
      await fetchProductCatalog(); // Refresh to get updated list
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Updates an existing item in the product catalog of the specified location.
  Future<void> updateCatalogItem(ProductCatalogItem product, String locationId, String itemId) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to update item', StackTrace.current);
      return;
    }
    try {
      await _supplierDataService.updateProductCatalogItem(
         locationId: locationId,
         itemId: itemId,
        product: product.toJson(), // Required to convert ProductCatalogItem to Map<String, dynamic>
       );
      await fetchProductCatalog(); // Refresh to get updated list
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Deletes an item from the product catalog of the specified location.
  Future<void> deleteCatalogItem(String itemId,  String locationId) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to delete item', StackTrace.current);
      return;
    }
    try {
      await _supplierDataService.deleteProductCatalogItem(
         locationId: locationId,
         itemId: itemId,
      );
      await fetchProductCatalog(); // Refresh to get updated list
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}


