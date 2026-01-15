

// amenities_supplier/utilities/navigation_service.dart (UPDATED)
import 'package:flutter/material.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Supplier App Specific Routes
  static const String splash = '/splash';
  static const String supplierLogin = '/supplierLogin';
  static const String supplierOtpVerification = '/supplierOtpVerification';
  static const String supplierHome = '/supplierHome';
  static const String productCatalog = '/productCatalog';
  static const String managePromotions = '/managePromotions';
  static const String manageLocations = '/manageLocations';
  static const String manageDeliverers = '/manageDeliverers'; // NEW: Route for manage deliverers screen
  static const String incomingOrders = '/incomingOrders';
  static const String supplierOrderDetails = '/supplierOrderDetails';
  static const String rateUser = '/rateUser';
  static const String supplierProfile = '/supplierProfile';

  static Future<dynamic> pushNamed(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!
        .pushNamed(routeName, arguments: arguments);
  }

  static Future<dynamic> pushReplacementNamed(String routeName,
      {Object? arguments}) {
    return navigatorKey.currentState!
        .pushReplacementNamed(routeName, arguments: arguments);
  }

  static void pop() {
    navigatorKey.currentState!.pop();
  }
}