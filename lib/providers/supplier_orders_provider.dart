
// amenities_supplier/providers/supplier_orders_provider.dart (UPDATED - to ensure fetch updates AssignedDelivererName)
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

// Supplier Orders Provider (remains largely the same, but order model now has supplier_location_id)
final supplierOrdersProvider = StateNotifierProvider.autoDispose<SupplierOrdersNotifier, AsyncValue<List<SupplierOrder>>>((ref) {
  final currentSupplierId = ref.watch(supplierAuthProvider.select((supplier) => supplier?.supplierId));
  return SupplierOrdersNotifier(ref.read(mockSupplierOrderServiceProvider), currentSupplierId);
});

class SupplierOrdersNotifier extends StateNotifier<AsyncValue<List<SupplierOrder>>> {
  final MockSupplierOrderService _orderService;
  final String? _supplierId;

  SupplierOrdersNotifier(this._orderService, this._supplierId) : super(const AsyncValue.loading()) {
    if (_supplierId != null) {
      fetchSupplierOrders();
    } else {
      state = AsyncValue.error('No supplier logged in to load orders', StackTrace.current);
    }
  }

  /// Fetches all orders for the logged-in supplier.
  Future<void> fetchSupplierOrders() async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier ID available to fetch orders', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final orders = await _orderService.getIncomingOrders();
      state = AsyncValue.data(orders);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Updates the status of a specific order.
  Future<void> updateOrderStatus(String orderId, String newStatus, {DateTime? estimatedDeliveryTime}) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to update order status', StackTrace.current);
      return;
    }
    try {
      await _orderService.updateOrderStatus(orderId, newStatus,  estimatedDeliveryTime);
      await fetchSupplierOrders(); // Refresh to get updated list
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // NEW: Assign a deliverer to an order
  Future<void> assignDeliverer(String orderId, String? delivererId) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to assign deliverer', StackTrace.current);
      return;
    }
    try {
      await _orderService.assignDelivererToOrder(orderId, delivererId);
      await fetchSupplierOrders(); // Refresh to get updated list and deliverer name
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Processes payment for an order.
  Future<void> processOrderPayment(String orderId, String paymentMethod, double amount) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to process payment', StackTrace.current);
      return;
    }
    try {
      await _orderService.processPayment(orderId, paymentMethod, amount);
      await fetchSupplierOrders(); // Refresh to get updated list
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Rates a user after order completion.
  Future<void> rateUser(String userId, int rating, String? comment) async {
    if (_supplierId == null) {
      state = AsyncValue.error('No supplier logged in to rate user', StackTrace.current);
      return;
    }
    try {
      await _orderService.rateUser(userId, _supplierId!, rating, comment);
      // No need to refresh orders for user rating
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
