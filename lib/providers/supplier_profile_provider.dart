import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Existing Supplier model
import 'package:amenities_supplier/models/order.dart'; // Existing Order model
import 'package:amenities_supplier/models/supplier_models.dart'; // New Supplier-specific models
import 'package:amenities_supplier/services/mock_supplier_auth_service.dart';
import 'package:amenities_supplier/services/mock_supplier_data_service.dart';
import 'package:amenities_supplier/services/mock_supplier_order_service.dart';
import 'package:amenities_supplier/services/preferences_service.dart'; // Re-use PreferencesService

// Supplier Profile Provider
// This provider will now fetch the entire supplier object including all locations
final supplierProfileProvider = StateNotifierProvider.autoDispose<SupplierProfileNotifier, AsyncValue<Supplier>>((ref) {
  final currentSupplier = ref.watch(supplierAuthProvider);
  return SupplierProfileNotifier(ref.read(mockSupplierDataServiceProvider), currentSupplier?.supplierId);
});

class SupplierProfileNotifier extends StateNotifier<AsyncValue<Supplier>> {
  final MockSupplierDataService _supplierDataService;
  final String? _supplierId;

  SupplierProfileNotifier(this._supplierDataService, this._supplierId) : super(const AsyncValue.loading()) {
    if (_supplierId != null) {
      fetchSupplierProfile();
    } else {
      state = AsyncValue.error('No supplier logged in', StackTrace.current);
    }
  }

  /// Fetches the supplier's profile details including all locations.
  Future<void> fetchSupplierProfile() async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier ID available to fetch profile', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final profile = await _supplierDataService.getSupplierProfile();
      state = AsyncValue.data(profile);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // /// Updates the supplier's core profile (name, contact, delivery fee).
  // Future<void> updateProfile({
  //   String? name,
  //   String? contactPhone,
  //   String? imageUrl,
  //   double? deliveryFeePerKm,
  // }) async {
  //   if (_supplierId == null) {
  //     state = AsyncValue.error('No supplier logged in to update profile', StackTrace.current);
  //     return;
  //   }
  //   state = const AsyncValue.loading();
  //   try {
  //     await _supplierDataService.updateSupplierProfile(
  //       _supplierId!,
  //       name: name,
  //       contactPhone: contactPhone,
  //       imageUrl: imageUrl,
  //       deliveryFeePerKm: deliveryFeePerKm,
  //     );
  //     await fetchSupplierProfile(); // Refresh after update
  //   } catch (e, stack) {
  //     state = AsyncValue.error(e, stack);
  //   }
  // }

 /// Adds a new location for the supplier.
Future<void> addLocation({
  required String locationName,
  required String address,
  required Coordinates coordinates,
  List<Map<String, dynamic>>? productCatalog,
}) async {
  if (_supplierId == null) {
    state = AsyncValue.error('No supplier logged in to add location', StackTrace.current);
    return;
  }
  state = const AsyncValue.loading();
  try {
    await _supplierDataService.addSupplierLocation(
      locationName: locationName,
      address: address,
      coordinates: coordinates,
      productCatalog: productCatalog ?? [],
    );
    await fetchSupplierProfile(); // Refresh after update
  } catch (e, stack) {
    state = AsyncValue.error(e, stack);
  }
}


 /// Adds a new location for the supplier.
Future<void> updateLocation({
  required String locationId,
  required String locationName,
  required String address,
  required Coordinates coordinates,
  List<Map<String, dynamic>>? productCatalog,
}) async {
  if (_supplierId == null) {
    state = AsyncValue.error('No supplier logged in to add location', StackTrace.current);
    return;
  }
  state = const AsyncValue.loading();
  try {
    await _supplierDataService.updateSupplierLocation(
      locationName: locationName,
      locationId: locationId,
      address: address,
      coordinates: coordinates,
      productCatalog: productCatalog ?? [],
    );
    await fetchSupplierProfile(); // Refresh after update
  } catch (e, stack) {
    state = AsyncValue.error(e, stack);
  }
}



  /// Deletes a location for the supplier.
  Future<void> deleteLocation(String locationId) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to delete location', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      await _supplierDataService.deleteSupplierLocation(locationId);
      await fetchSupplierProfile(); // Refresh after update
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
