import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:amenities_supplier/models/order.dart'; // Existing Order model
import 'package:amenities_supplier/models/supplier_models.dart'; // New Supplier-specific models
import 'package:amenities_supplier/models/deliverer.dart'; // NEW: Import Deliverer model
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amenities_supplier/constants.dart';


/// A service for managing orders from the supplier's perspective using actual APIs.
class MockSupplierOrderService {
  final ApiClient _apiClient;

  MockSupplierOrderService(this._apiClient);

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('supplier_token') ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }
 Future<List<SupplierOrder>> getIncomingOrders() async { // Changed return type to List<SupplierOrder>
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/incoming-orders',
      headers: headers,
      {}, // No specific body parameters mentioned for this GET equivalent in Postman
    );

    if (response['result_code'] == 1) {
      final List<dynamic> orderData = response['orders']; // Assuming 'orders' key
      // Map to SupplierOrder directly
      try {
        return orderData.map((json) => SupplierOrder.fromJson(json)).toList();
      } catch (e, stack) {
        print('Error parsing SupplierOrder: $e'); // Print the error
        print('Stack trace: $stack'); // Print the stack trace
        rethrow; // Re-throw the error to propagate it
      }
    } else {
      throw Exception(response['message'] ?? 'Failed to fetch incoming orders.');
    }
  }

  /// Assigns a deliverer to an order using the API.
  Future<Order> assignDelivererToOrder(String orderId, String? delivererId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/assign-deliverer',
      headers: headers,
      {
        'order_id': orderId,
        'deliverer_id': delivererId,
      },
    );

    if (response['result_code'] == 1) {
      return Order.fromJson(response['order']); // Assuming 'order' key
    } else {
      throw Exception(response['message'] ?? 'Failed to assign deliverer to order.');
    }
  }

  /// Updates the status of an order using the API.
  Future<Order> updateOrderStatus(String orderId, String status, DateTime? estimated_delivery_time) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/update-order-status',
      headers: headers,
      {
        'order_id': orderId,
        'status': status,
        'estimated_delivery_time': estimated_delivery_time,
      },
    );

    if (response['result_code'] == 1) {
      return Order.fromJson(response['order']); // Assuming 'order' key
    } else {
      throw Exception(response['message'] ?? 'Failed to update order status.');
    }
  }

  /// Deletes an order from the supplier's view using the API.
  Future<void> deleteOrder(String orderId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/delete-order',
      headers: headers,
      {'order_id': orderId},
    );

    if (response['result_code'] != 1) {
      throw Exception(response['message'] ?? 'Failed to delete order.');
    }
  }

  /// Undeletes an order from the supplier's view using the API.
  Future<void> undeleteOrder(String orderId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/undelete-order',
      headers: headers,
      {'order_id': orderId},
    );

    if (response['result_code'] != 1) {
      throw Exception(response['message'] ?? 'Failed to undelete order.');
    }
  }

  // The following methods do not have direct API equivalents in the provided Postman collection for suppliers.
  // Therefore, they are marked as unimplemented.

  /// Processes a payment for an order.
  /// This functionality is not available via the provided supplier APIs.
  Future<void> processPayment(String orderId, String paymentMethod, double amount) async {
    throw UnimplementedError('processPayment not implemented for MockSupplierOrderService: No corresponding API route found.');
  }

  /// Records a rating given by a supplier to a user.
  /// This functionality is not available via the provided supplier APIs.
  Future<void> rateUser(String userId, String supplierId, int rating, String? comment) async {
    throw UnimplementedError('rateUser not implemented for MockSupplierOrderService: No corresponding API route found.');
  }
}

final mockSupplierOrderServiceProvider = Provider<MockSupplierOrderService>((ref) {
  return MockSupplierOrderService(ApiClient());
});