// amenities_supplier/main.dart (UPDATED)
import 'package:amenities_supplier/app_themes.dart';
import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/providers/locale_provider.dart';
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:amenities_supplier/providers/theme_provider.dart';
import 'package:amenities_supplier/screens/splash_screen.dart';
import 'package:amenities_supplier/screens/supplier_home_screen.dart';
import 'package:amenities_supplier/screens/supplier_login_screen.dart';
import 'package:amenities_supplier/screens/supplier_otp_verification_screen.dart';
import 'package:amenities_supplier/screens/supplier_profile_screen.dart';
import 'package:amenities_supplier/screens/product_catalog_screen.dart';
import 'package:amenities_supplier/screens/incoming_orders_screen.dart';
import 'package:amenities_supplier/screens/supplier_order_details_screen.dart';
import 'package:amenities_supplier/screens/manage_locations_screen.dart'; // Changed from set_location_screen.dart
import 'package:amenities_supplier/screens/manage_promotions_screen.dart';
import 'package:amenities_supplier/screens/manage_deliverers_screen.dart'; // NEW: Import manage deliverers screen
import 'package:amenities_supplier/screens/rate_user_screen.dart';
import 'package:amenities_supplier/services/preferences_service.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeProvider);
    final preferencesService = ref.watch(preferencesServiceProvider);

    return FutureBuilder<double>(
      future: preferencesService.getFontSize(),
      builder: (context, snapshot) {
        final fontSize = snapshot.data ?? 16.0;
        return MaterialApp(
          title: 'Amenities Supplier App',
          theme: AppThemes.lightTheme.copyWith(
            textTheme: AppThemes.lightTheme.textTheme.apply(
              fontSizeFactor: fontSize / 16.0,
            ),
          ),
          darkTheme: AppThemes.darkTheme.copyWith(
            textTheme: AppThemes.darkTheme.textTheme.apply(
              fontSizeFactor: fontSize / 16.0,
            ),
          ),
          themeMode: themeMode,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('sw'),
          ],
          navigatorKey: NavigationService.navigatorKey,
          initialRoute: NavigationService.splash, // Splash screen will decide
          routes: {
            NavigationService.splash: (context) => const SplashScreen(),
            NavigationService.supplierLogin: (context) => const SupplierLoginScreen(),
            NavigationService.supplierOtpVerification: (context) => SupplierOtpVerificationScreen(
                  email: (ModalRoute.of(context)!.settings.arguments as Map)['email'],
                ),
            NavigationService.supplierHome: (context) => const SupplierHomeScreen(),
            // ProductCatalogScreen now requires a locationId
            NavigationService.productCatalog: (context) => ProductCatalogScreen(
                  locationId: (ModalRoute.of(context)!.settings.arguments as Map)['locationId'],
                  locationName: (ModalRoute.of(context)!.settings.arguments as Map)['locationName'],
                  supplierCategory: (ModalRoute.of(context)!.settings.arguments as Map)['supplierCategory'],
                ),
            // NavigationService.managePromotions: (context) => const ManagePromotionsScreen(),
            NavigationService.manageLocations: (context) => const ManageLocationsScreen(), // Changed route name
            NavigationService.manageDeliverers: (context) => const ManageDeliverersScreen(), // NEW: Route
            NavigationService.incomingOrders: (context) => const IncomingOrdersScreen(),
            NavigationService.supplierOrderDetails: (context) => SupplierOrderDetailsScreen(
                  orderId: (ModalRoute.of(context)!.settings.arguments as Map)['orderId'],
                ),
            NavigationService.rateUser: (context) => RateUserScreen(
                  order: (ModalRoute.of(context)!.settings.arguments as Map)['order'],
                ),
            NavigationService.supplierProfile: (context) => const SupplierProfileScreen(),
          },
        );
      },
    );
  }
}
