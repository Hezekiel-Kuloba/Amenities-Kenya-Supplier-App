import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/models/supplier_models.dart';
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:amenities_supplier/providers/supplier_orders_provider.dart';
import 'package:amenities_supplier/providers/supplier_profile_provider.dart';
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:amenities_supplier/widgets/order_item_widget.dart'; // Re-use from user app
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Supplier Profile Screen (Modified to integrate with locations)
class SupplierProfileScreen extends ConsumerStatefulWidget {
  const SupplierProfileScreen({super.key});

  @override
  _SupplierProfileScreenState createState() => _SupplierProfileScreenState();
}

class _SupplierProfileScreenState extends ConsumerState<SupplierProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactPhoneController = TextEditingController();
  final TextEditingController _deliveryFeeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final supplier = ref.read(supplierProfileProvider).value;
      if (supplier != null) {
        _nameController.text = supplier.name;
        _contactPhoneController.text = supplier.contactPhone;
        _deliveryFeeController.text = (supplier.pricing.deliveryFeePerKm ?? 0.0).toStringAsFixed(2);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactPhoneController.dispose();
    _deliveryFeeController.dispose();
    super.dispose();
  }

  // Future<void> _updateProfile() async {
  //   if (!_formKey.currentState!.validate()) return;

  //   final translations = AppLocalizations.of(context)!;
  //   try {
  //     await ref.read(supplierProfileProvider.notifier).updateProfile(
  //           name: _nameController.text.trim(),
  //           contactPhone: _contactPhoneController.text.trim(),
  //           deliveryFeePerKm: double.parse(_deliveryFeeController.text.trim()),
  //         );
  //     if (mounted) {
  //       CustomDialogs.showSuccessDialog(
  //         context: context,
  //         title: translations.success,
  //         content: 'Profile updated successfully!',
  //       );
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       CustomDialogs.showErrorDialog(
  //         context: context,
  //         title: translations.error,
  //         content: e.toString(),
  //       );
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final supplierProfileState = ref.watch(supplierProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Profile', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: supplierProfileState.when(
        data: (supplier) => SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(supplier.imageUrl), // Use actual image URL
                    onBackgroundImageError: (exception, stackTrace) {
                      // Fallback to a placeholder icon if image fails to load
                      Image.asset('assets/images/placeholder_supplier.png'); // You might need a placeholder image asset
                    },
                    child: supplier.imageUrl.isEmpty ? Icon(Icons.store_mall_directory, size: 60) : null,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Supplier Name',
                    prefixIcon: const Icon(Icons.business),
                  ),
                  validator: (value) => value!.isEmpty ? 'Name cannot be empty' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contactPhoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Contact Phone',
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  validator: (value) => value!.isEmpty ? 'Phone number cannot be empty' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _deliveryFeeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'General Delivery Fee Per KM (\$)',
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  validator: (value) => value!.isEmpty || double.tryParse(value) == null ? 'Invalid fee' : null,
                ),
                const SizedBox(height: 24),
                // SizedBox(
                //   width: double.infinity,
                //   child: ElevatedButton.icon(
                //     icon: const Icon(Icons.save),
                //     label: Text(translations.save),
                //     onPressed: _updateProfile,
                //   ),
                // ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.location_on),
                    label: Text('Manage Your Locations'),
                    onPressed: () {
                      Navigator.pushNamed(context, NavigationService.manageLocations);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.local_offer),
                    label: Text('Manage Promotions'),
                    onPressed: () {
                      Navigator.pushNamed(context, NavigationService.managePromotions);
                    },
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: Text(translations.logout, style: TextStyle(color: Colors.red)),
                    onPressed: () async {
                      final confirm = await CustomDialogs.showConfirmationDialog(
                        context: context,
                        title: translations.logout,
                        content: translations.confirmLogout,
                      );
                      if (confirm) {
                        await ref.read(supplierAuthProvider.notifier).logout();
                        Navigator.pushReplacementNamed(context, NavigationService.supplierLogin);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error loading profile: $e')),
      ),
    );
  }
}
