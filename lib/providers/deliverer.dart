
// amenities_supplier/providers/deliverers_provider.dart (NEW FILE)
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amenities_supplier/models/deliverer.dart';
import 'package:amenities_supplier/services/mock_supplier_data_service.dart';
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';

/// Provider for managing deliverer data for the current supplier.
final deliverersProvider = StateNotifierProvider.autoDispose<DeliverersNotifier, AsyncValue<List<Deliverer>>>((ref) {
  final currentSupplierId = ref.watch(supplierAuthProvider.select((supplier) => supplier?.supplierId));
  return DeliverersNotifier(ref.read(mockSupplierDataServiceProvider), currentSupplierId);
});

class DeliverersNotifier extends StateNotifier<AsyncValue<List<Deliverer>>> {
  final MockSupplierDataService _supplierDataService;
  final String? _supplierId;

  DeliverersNotifier(this._supplierDataService, this._supplierId) : super(const AsyncValue.loading()) {
    if (_supplierId != null) {
      fetchDeliverers();
    } else {
      state = AsyncValue.error('No supplier logged in to load deliverers', StackTrace.current);
    }
  }

  /// Fetches all deliverers associated with the logged-in supplier.
  Future<void> fetchDeliverers() async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier ID available to fetch deliverers', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final deliverers = await _supplierDataService.getDeliverers();
      state = AsyncValue.data(deliverers);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
