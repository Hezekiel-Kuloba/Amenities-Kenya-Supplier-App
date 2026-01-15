// amenities_supplier/screens/splash_screen.dart (Modified for supplier app)
import 'package:amenities_supplier/constants.dart';
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:amenities_supplier/services/preferences_service.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));
    final supplier = ref.read(supplierAuthProvider);

    if (supplier == null) {
      Navigator.pushReplacementNamed(context, NavigationService.supplierLogin);
    } else {
      Navigator.pushReplacementNamed(context, NavigationService.supplierHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo_amenities.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}
