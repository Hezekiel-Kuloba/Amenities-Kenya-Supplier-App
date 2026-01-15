import 'dart:convert';
import 'package:amenities_supplier/constants.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Existing Supplier model
import 'package:amenities_supplier/models/order.dart'; // Existing Order model
import 'package:amenities_supplier/models/supplier_models.dart'; // New Supplier-specific models
import 'package:shared_preferences/shared_preferences.dart'; // Required for shared preferences

/// A service for supplier authentication using actual APIs.
class MockSupplierAuthService {
  final ApiClient _apiClient;

  MockSupplierAuthService(this._apiClient);

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('supplier_token') ?? ''; // Using 'supplier_token' for consistency
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Authenticates a supplier with email and password using the API.
  /// Returns the Supplier object if successful, throws an error otherwise.
 Future<Supplier> login(String email, String password) async {
  final headers = await _getAuthHeaders();
  final response = await _apiClient.post(
    '/suppliers/login',
    headers: headers,
    {
      'email': email,
      'password': password,
    },
  );

  if (response['result_code'] == 1) {
    // Parse the supplier object from the response
    final supplier = Supplier.fromJson(response['supplier']);

    // Store the token in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('supplier_token', supplier.token ?? '');

    return supplier;
  } else {
    throw Exception(response['message'] ?? 'Login failed');
  }
}

  // The following methods do not have direct API equivalents in the provided Postman collection for suppliers.
  // Therefore, they cannot be implemented using the provided API routes.

  /// Sends an OTP to the supplier's email for verification.
  /// This functionality is not available via the provided supplier APIs.
  Future<String> sendOtp(String email) async {
    throw UnimplementedError('sendOtp not implemented for MockSupplierAuthService: No corresponding API route found.');
  }

  /// Verifies the OTP provided by the supplier.
  /// This functionality is not available via the provided supplier APIs.
  Future<Supplier> verifyOtp(String email, String otp) async {
    throw UnimplementedError('verifyOtp not implemented for MockSupplierAuthService: No corresponding API route found.');
  }

  /// Logs out a supplier.
  /// This functionality is not directly available via a dedicated logout API for suppliers.
  /// A client-side token invalidation might be sufficient, or an API call to a general session invalidation endpoint if available.
  Future<void> logout(String supplierId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('supplier_token'); // Clear the token client-side
    // No API call here as there's no explicit supplier logout endpoint in the collection.
  }

  /// Checks if a supplier is logged in based on a token.
  /// This can be partially simulated by attempting to fetch the supplier profile.
  Future<Supplier?> checkLoginStatus(String token) async {
    if (token.isEmpty) return null;

    try {
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
      final response = await _apiClient.post(
        '/suppliers/profile', // Using get profile to check token validity
        headers: headers,
        {}, // No body needed for GET profile
      );

      if (response['result_code'] == 1) {
        return Supplier.fromJson(response['supplier']);
      } else {
        // Token might be invalid or expired
        return null;
      }
    } catch (e) {
      // Handle network errors or API errors indicating invalid token
      print('Error checking login status: $e');
      return null;
    }
  }
}


