import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:amenities_supplier/models/supplier.dart';
import 'package:amenities_supplier/models/order.dart';
import 'package:amenities_supplier/models/supplier_models.dart';
import 'package:amenities_supplier/models/deliverer.dart'; // Import Deliverer model
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amenities_supplier/constants.dart';

/// A service for managing supplier-specific data like profile, promotions, locations, and deliverers using actual APIs.
class MockSupplierDataService {
  final ApiClient _apiClient;

  MockSupplierDataService(this._apiClient);

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('supplier_token') ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Fetches the profile of a specific supplier using the API.
  Future<Supplier> getSupplierProfile() async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/profile',
      headers: headers,
      {}, // No body needed for GET profile as per Postman, but sending empty for POST
    );

    if (response['result_code'] == 1) {
      return Supplier.fromJson(response['supplier']);
    } else {
      throw Exception(
        response['message'] ?? 'Failed to fetch supplier profile.',
      );
    }
  }

  /// Updates the supplier's profile using the API.
  Future<Supplier> updateSupplierProfile({
    required String supplierId,
    String? name,
    String? email,
    String? phoneNumber,
    String? address,
    String? city,
    String? country,
    String? password,
  }) async {
    final headers = await _getAuthHeaders();
    final data = {
      'supplier_id': supplierId,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (country != null) 'country': country,
      if (password != null) 'password': password,
    };

    final response = await _apiClient.post(
      '/suppliers/update-profile',
      headers: headers,
      data,
    );

    if (response['result_code'] == 1) {
      return Supplier.fromJson(response['supplier']);
    } else {
      throw Exception(
        response['message'] ?? 'Failed to update supplier profile.',
      );
    }
  }

  /// Fetches all locations for a specific supplier using the API.
  Future<List<SupplierLocation>> getSupplierLocations(String supplierId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/locations',
      headers: headers,
      {}, // No body needed for GET locations
    );

    if (response['result_code'] == 1) {
      final List<dynamic> locationData = response['locations'];
      return locationData
          .map((json) => SupplierLocation.fromJson(json))
          .toList();
    } else {
      throw Exception(
        response['message'] ?? 'Failed to fetch supplier locations.',
      );
    }
  }

  /// Adds a new location for the supplier using the API.
Future<SupplierLocation> addSupplierLocation({
  required String locationName,
  required String address,
  required Coordinates coordinates,
  List<Map<String, dynamic>>? productCatalog,
}) async {
  final headers = await _getAuthHeaders();
  final response = await _apiClient.post(
    '/suppliers/add-location',
    headers: headers,
    {
      'location_name': locationName,
      'address': address,
      'coordinates': coordinates.toJson(),
      'product_catalog': productCatalog ?? [],
    },
  );

  if (response['result_code'] == 1) {
    return SupplierLocation.fromJson(response['location']);
  } else {
    throw Exception(
      response['message'] ?? 'Failed to add supplier location.',
    );
  }
}

  /// Adds a new location for the supplier using the API.
Future<SupplierLocation> updateSupplierLocation({
  required String locationId,
  required String locationName,
  required String address,
  required Coordinates coordinates,
  List<Map<String, dynamic>>? productCatalog,
}) async {
  final headers = await _getAuthHeaders();
  final response = await _apiClient.post(
    '/suppliers/update-location',
    headers: headers,
    {
      'location_id': locationId,
      'location_name': locationName,
      'address': address,
      'coordinates': coordinates.toJson(),
      'product_catalog': productCatalog ?? [],
    },
  );

  if (response['result_code'] == 1) {
    return SupplierLocation.fromJson(response['location']);
  } else {
    throw Exception(
      response['message'] ?? 'Failed to add supplier location.',
    );
  }
}



  /// Deletes a supplier location using the API.
  Future<void> deleteSupplierLocation(String locationId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/delete-location',
      headers: headers,
      {'location_id': locationId},
    );

    if (response['result_code'] != 1) {
      throw Exception(
        response['message'] ?? 'Failed to delete supplier location.',
      );
    }
  }

  /// Fetches the product catalog for a specific supplier using the API.
  Future<List<ProductCatalogItem>> getProductCatalog(String locationId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/product-catalog',
      headers: headers,
      {'location_id': locationId},
    );

    if (response['result_code'] == 1) {
      final List<dynamic> productData = response['product_catalog'];
      return productData
          .map((json) => ProductCatalogItem.fromJson(json))
          .toList();
    } else {
      throw Exception(
        response['message'] ?? 'Failed to fetch product catalog.',
      );
    }
  }

  /// Adds a new product to the supplier's catalog using the API.
  Future<ProductCatalogItem> addProductCatalogItem({
    required String locationId,
    required Map<String, dynamic> product,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/add-product',
      headers: headers,
      {'location_id': locationId, 'product': product},
    );

    if (response['result_code'] == 1) {
      return ProductCatalogItem.fromJson(response['product']);
    } else {
      throw Exception(
        response['message'] ?? 'Failed to add product to catalog.',
      );
    }
  }

  /// Adds a new product to the supplier's catalog using the API.
  Future<ProductCatalogItem> updateProductCatalogItem({
    required String locationId,
    required String itemId,
    required Map<String, dynamic> product,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient
        .post('/suppliers/update-product', headers: headers, {
          'location_id': locationId,
          "item_id": itemId,
          "updated_product_data": product,
        });

    if (response['result_code'] == 1) {
      return ProductCatalogItem.fromJson(response['product']);
    } else {
      throw Exception(
        response['message'] ?? 'Failed to update product to catalog.',
      );
    }
  }

  /// Adds a new product to the supplier's catalog using the API.
  Future<ProductCatalogItem> deleteProductCatalogItem({
    required String locationId,
    required String itemId,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient
        .post('/suppliers/delete-product', headers: headers, {
          'location_id': locationId,
          "item_id": itemId,
        });

    if (response['result_code'] == 1) {
      return ProductCatalogItem.fromJson(response['product']);
    } else {
      throw Exception(
        response['message'] ?? 'Failed to delete product to catalog.',
      );
    }
  }



  /// Fetches all promotions for a specific supplier using the API.
  Future<List<Promotion>> getPromotions(String supplierId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/promotions',
      headers: headers,
      {}, // No body needed for GET promotions
    );

    if (response['result_code'] == 1) {
      final List<dynamic> promotionData = response['promotions'];
      return promotionData.map((json) => Promotion.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to fetch promotions.');
    }
  }

  /// Adds a new promotion for the supplier using the API.
  Future<Promotion> addPromotion({
    required String title,
    required String description,
    required double discountRate,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient
        .post('/suppliers/add-promotion', headers: headers, {
          'title': title,
          'description': description,
          'discount_rate': discountRate,
          if (startDate != null) 'start_date': startDate.toIso8601String(),
          if (endDate != null) 'end_date': endDate.toIso8601String(),
        });

    if (response['result_code'] == 1) {
      return Promotion.fromJson(response['promotion']);
    } else {
      throw Exception(response['message'] ?? 'Failed to add promotion.');
    }
  }

  /// Updates an existing promotion for the supplier using the API.
  Future<Promotion> updatePromotion({
    required String promotionId,
    String? title,
    String? description,
    double? discountRate,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final headers = await _getAuthHeaders();
    final data = {
      'promotion_id': promotionId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (discountRate != null) 'discount_rate': discountRate,
      if (startDate != null) 'start_date': startDate.toIso8601String(),
      if (endDate != null) 'end_date': endDate.toIso8601String(),
    };

    final response = await _apiClient.post(
      '/suppliers/update-promotion',
      headers: headers,
      data,
    );

    if (response['result_code'] == 1) {
      return Promotion.fromJson(response['promotion']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update promotion.');
    }
  }

  /// Deletes a promotion using the API.
  Future<void> deletePromotion(String promotionId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/delete-promotion',
      headers: headers,
      {'promotion_id': promotionId},
    );

    if (response['result_code'] != 1) {
      throw Exception(response['message'] ?? 'Failed to delete promotion.');
    }
  }


  /// Fetches deliverers for a specific supplier using the API.
  Future<List<Deliverer>> getDeliverers() async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/deliverers',
      headers: headers,
      {}, // No body needed for GET deliverers
    );

    if (response['result_code'] == 1) {
      final List<dynamic> delivererData = response['deliverers'];
      return delivererData.map((json) => Deliverer.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to fetch deliverers.');
    }
  }

  /// Adds a new deliverer for the supplier using the API.
  Future<Deliverer> addDeliverer({
    required String name,
    required String email,
    required String phoneNumber,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/suppliers/add-deliverer',
      headers: headers,
      {'name': name, 'email': email, 'phone_number': phoneNumber},
    );

    if (response['result_code'] == 1) {
      return Deliverer.fromJson(response['deliverer']);
    } else {
      throw Exception(response['message'] ?? 'Failed to add deliverer.');
    }
  }

  /// Updates an existing deliverer for the supplier using the API.
  Future<Deliverer> updateDeliverer({
    required String delivererId,
    String? name,
    String? email,
    String? phoneNumber,
  }) async {
    final headers = await _getAuthHeaders();
    final data = {
      'deliverer_id': delivererId,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
    };

    final response = await _apiClient.post(
      '/suppliers/update-deliverer',
      headers: headers,
      data,
    );

    if (response['result_code'] == 1) {
      return Deliverer.fromJson(response['deliverer']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update deliverer.');
    }
  }
}

final mockSupplierDataServiceProvider = Provider<MockSupplierDataService>((
  ref,
) {
  return MockSupplierDataService(ApiClient());
});
