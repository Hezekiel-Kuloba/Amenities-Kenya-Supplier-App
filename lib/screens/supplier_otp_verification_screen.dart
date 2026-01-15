import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Import updated Supplier model
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:amenities_supplier/providers/supplier_orders_provider.dart'; // For incoming orders
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

/// Supplier OTP Verification Screen
class SupplierOtpVerificationScreen extends ConsumerStatefulWidget {
  final String email;

  const SupplierOtpVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  _SupplierOtpVerificationScreenState createState() => _SupplierOtpVerificationScreenState();
}

class _SupplierOtpVerificationScreenState extends ConsumerState<SupplierOtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(supplierAuthProvider.notifier).verifyOtp(
            widget.email,
            _otpController.text.trim(),
          );
      if (mounted) {
        CustomDialogs.showSuccessDialog(
          context: context,
          title: AppLocalizations.of(context)!.success,
          content: 'OTP Verified. Logging in...',
        ).then((_) => Navigator.pushReplacementNamed(context, NavigationService.supplierHome));
      }
    } catch (e) {
      if (mounted) {
        CustomDialogs.showErrorDialog(
          context: context,
          title: AppLocalizations.of(context)!.error,
          content: 'Invalid OTP. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOtp() async {
    setState(() => _isLoading = true);
    try {
      final otp = await ref.read(supplierAuthProvider.notifier).sendOtp(widget.email);
      if (mounted) {
        CustomDialogs.showSuccessDialog(
          context: context,
          title: AppLocalizations.of(context)!.success,
          content: 'New OTP sent to ${widget.email}: $otp', // For demo purposes
        );
      }
    } catch (e) {
      if (mounted) {
        CustomDialogs.showErrorDialog(
          context: context,
          title: AppLocalizations.of(context)!.error,
          content: e.toString(),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final translations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: size.height * 0.1),
                        Center(
                          child: Image.asset(
                            'assets/images/logo_amenities.png',
                            width: 150,
                            height: 150,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 32.0),
                        Text(
                          'Enter the 6-digit code sent to ${widget.email}.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        // PinCodeTextField for OTP input
                        TextFormField( // Replaced PinCodeTextField with TextFormField for simplicity and compatibility
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: InputDecoration(
                            labelText: 'OTP',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) {
                            if (value == null || value.length != 6 || int.tryParse(value) == null) {
                              return translations.otpInvalid;
                            }
                            return null;
                          },
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _verifyOtp,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0)
                              : Text(translations.verify),
                        ),
                        const SizedBox(height: 16.0),
                        Center(
                          child: TextButton(
                            onPressed: _isLoading ? null : _resendOtp,
                            child: Text(
                              translations.resendOtp,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24.0),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
