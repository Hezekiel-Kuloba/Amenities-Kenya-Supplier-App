import 'package:amenities_supplier/constants.dart';
import 'package:amenities_supplier/services/preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Existing Supplier model
import 'package:amenities_supplier/services/mock_supplier_auth_service.dart';
// Auth Provider for Suppliers
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';


// Auth Provider for Suppliers
final supplierAuthProvider = StateNotifierProvider<SupplierAuthNotifier, Supplier?>((ref) {
  return SupplierAuthNotifier(ref.read(preferencesServiceProvider), MockSupplierAuthService(ApiClient()));
});

class SupplierAuthNotifier extends StateNotifier<Supplier?> {
  final PreferencesService _preferencesService;
  final MockSupplierAuthService _authService;
  static const String _supplierTokenKey = 'supplier_token';

  SupplierAuthNotifier(this._preferencesService, this._authService) : super(null) {
    _checkLoginStatus();
  }

  /// Checks if a supplier is already logged in from previous sessions.
  Future<void> _checkLoginStatus() async {
    final token = await _preferencesService.getString(_supplierTokenKey);
    if (token != null) {
      try {
        final supplier = await _authService.checkLoginStatus(token);
        if (supplier != null) {
          state = supplier;
        } else {
          await _preferencesService.remove(_supplierTokenKey); // Clear invalid token
        }
      } catch (e) {
        print('Error checking supplier login status: $e');
        await _preferencesService.remove(_supplierTokenKey); // Clear token on error
      }
    }
  }

  /// Handles supplier login.
Future<String> login(String email, String password) async {
  try {
    final supplier = await _authService.login(email, password);
    state = supplier;
    if (supplier.token == null) {
      throw Exception("Login failed: Token is null");
    }
    await _preferencesService.setString(_supplierTokenKey, supplier.token!);
    return supplier.token!;
  } catch (e, stackTrace) {
    // Log error with stack trace using logger (preferred)
    
    // Fallback: Log using print for simplicity
    print('Error: $e\nStackTrace: $stackTrace');
    rethrow; // Rethrow to allow caller to handle the error
  }
}
  /// Sends an OTP to the supplier's email.
  Future<String> sendOtp(String email) async {
    try {
      return await _authService.sendOtp(email);
    } catch (e) {
      rethrow;
    }
  }

  /// Verifies the OTP and logs in the supplier.
  Future<void> verifyOtp(String email, String otp) async {
    try {
      final supplier = await _authService.verifyOtp(email, otp);
      state = supplier;
      await _preferencesService.setString(_supplierTokenKey, supplier.token!); // Save token
    } catch (e) {
      rethrow;
    }
  }

  /// Logs out the current supplier.
  Future<void> logout() async {
    if (state == null) return;
    try {
      await _authService.logout(state!.supplierId);
      await _preferencesService.remove(_supplierTokenKey);
      state = null;
    } catch (e) {
      rethrow;
    }
  }
}



// Mock Services Providers (expose mock services to providers)
final mockSupplierAuthServiceProvider = Provider<MockSupplierAuthService>((ref) {
  return MockSupplierAuthService(ApiClient());
});
