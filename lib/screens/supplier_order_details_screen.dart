// amenities_supplier/screens/supplier_order_details_screen.dart (UPDATED)
import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Updated Supplier model
import 'package:amenities_supplier/models/supplier_models.dart'; // Contains SupplierOrder
import 'package:amenities_supplier/models/order.dart'; // Import the base Order model
import 'package:amenities_supplier/models/deliverer.dart'; // NEW: Import Deliverer model
import 'package:amenities_supplier/providers/deliverer.dart';
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:amenities_supplier/providers/supplier_orders_provider.dart';
import 'package:amenities_supplier/providers/supplier_profile_provider.dart';
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:amenities_supplier/widgets/order_item_widget.dart'; // Re-use from user app
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart'; // Import for firstWhereOrNull
import 'package:url_launcher/url_launcher.dart'; // For opening maps

/// Supplier Order Details Screen (Minor change: display supplier location if available)
class SupplierOrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;

  const SupplierOrderDetailsScreen({super.key, required this.orderId});

  @override
  _SupplierOrderDetailsScreenState createState() => _SupplierOrderDetailsScreenState();
}

class _SupplierOrderDetailsScreenState extends ConsumerState<SupplierOrderDetailsScreen> {
  DateTime? _selectedEstimatedDeliveryTime;
  final TextEditingController _estimatedTimeController = TextEditingController();
  String? _selectedDelivererId; // NEW: For assigning deliverers

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Initialize _selectedDelivererId only after deliverers are loaded
      // This is moved to the build method where deliverersState is available
    });
  }

  @override
  void dispose() {
    _estimatedTimeController.dispose();
    super.dispose();
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    final translations = AppLocalizations.of(context)!;
    try {
      await ref.read(supplierOrdersProvider.notifier).updateOrderStatus(
            widget.orderId,
            newStatus,
            estimatedDeliveryTime: _selectedEstimatedDeliveryTime,
          );
      if (mounted) {
        CustomDialogs.showSuccessDialog(
          context: context,
          title: translations.success,
          content: 'Order status updated to $newStatus.',
        );
      }
    } catch (e) {
      if (mounted) {
        CustomDialogs.showErrorDialog(
          context: context,
          title: translations.error,
          content: e.toString(),
        );
      }
    }
  }

  Future<void> _assignDeliverer(String? delivererId) async {
    final translations = AppLocalizations.of(context)!;
    try {
      await ref.read(supplierOrdersProvider.notifier).assignDeliverer(widget.orderId, delivererId);
      if (mounted) {
        CustomDialogs.showSuccessDialog(
          context: context,
          title: translations.success,
          content: delivererId == null ? 'Deliverer unassigned.' : 'Deliverer assigned successfully.',
        );
      }
    } catch (e) {
      if (mounted) {
        CustomDialogs.showErrorDialog(
          context: context,
          title: translations.error,
          content: e.toString(),
        );
      }
    }
  }

  Future<void> _pickEstimatedDeliveryTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedEstimatedDeliveryTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedEstimatedDeliveryTime ?? DateTime.now()),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedEstimatedDeliveryTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          _estimatedTimeController.text = DateFormat('yyyy-MM-dd HH:mm').format(_selectedEstimatedDeliveryTime!.toLocal());
        });
      }
    }
  }

  // NEW: Function to open maps
  Future<void> _openMaps(double lat, double lon) async {
    final String googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&travelmode=driving';
    final String appleMapsUrl = 'https://maps.apple.com/?daddr=$lat,$lon';

    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl));
    } else if (Theme.of(context).platform == TargetPlatform.iOS && await canLaunchUrl(Uri.parse(appleMapsUrl))) {
      await launchUrl(Uri.parse(appleMapsUrl));
    } else {
      CustomDialogs.showErrorDialog(
        context: context,
        title: 'Error',
        content: 'Could not launch maps. Please ensure you have a map app installed.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final ordersState = ref.watch(supplierOrdersProvider);
    final deliverersState = ref.watch(deliverersProvider); // NEW: Watch deliverers provider
    
    // Using firstWhereOrNull for safer lookup
    final order = ordersState.value?.firstWhereOrNull(
      (o) => o.orderId == widget.orderId,
    );

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: Text(translations.error)),
        body: Center(child: Text('Order not found.')),
      );
    }

    // Ensure _selectedDelivererId is valid based on available deliverers
    deliverersState.whenData((deliverers) {
      if (_selectedDelivererId == null && order.assignedDelivererId != null) {
        // If an assigned deliverer exists for the order, but _selectedDelivererId is null (e.g., initial state)
        // Check if the assigned deliverer is in the current list of available deliverers.
        final assignedDelivererExists = deliverers.any((d) => d.delivererId == order.assignedDelivererId);
        if (assignedDelivererExists) {
          // If the assigned deliverer is valid, set _selectedDelivererId to it.
          _selectedDelivererId = order.assignedDelivererId;
        } else {
          // If the assigned deliverer is not found, set _selectedDelivererId to null
          // to prevent the dropdown from trying to select a non-existent value.
          _selectedDelivererId = null;
        }
      } else if (_selectedDelivererId != null && !deliverers.any((d) => d.delivererId == _selectedDelivererId)) {
        // If _selectedDelivererId has a value but that deliverer is no longer in the list, reset it to null.
        _selectedDelivererId = null;
      }
      // If order.assignedDelivererId is null, _selectedDelivererId will remain null (which is correct for "Unassign").
    });


    final supplierProfile = ref.watch(supplierProfileProvider).value;
    // CORRECTED: Lookup fulfillingLocation using order.supplierLocationId and firstWhereOrNull
    final SupplierLocation? fulfillingLocation = supplierProfile?.locations.firstWhereOrNull(
      (loc) => loc.locationId == order.supplierLocationId,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.orderId.substring(0, 8)}', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Customer Name: ${order.userName}', style: Theme.of(context).textTheme.titleMedium),
                    Text('Customer Phone: ${order.userPhoneNumber}', style: Theme.of(context).textTheme.bodyMedium),
                    if (fulfillingLocation != null) ...[
                      const SizedBox(height: 12),
                      Text('Fulfilling from: ${fulfillingLocation.locationName} (${fulfillingLocation.address})', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                    const SizedBox(height: 16),
                    Text('Delivery Address: ${order.deliveryAddress.address}', style: Theme.of(context).textTheme.bodyLarge),
                    Text('Category: ${order.category}', style: Theme.of(context).textTheme.bodyLarge),
                    Text('Instructions: ${order.instructions}', style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    Text('Order Details:', style: Theme.of(context).textTheme.titleSmall),
                    OrderItemWidget(details: order.details, category: order.category),
                    const SizedBox(height: 16),
                    Text('Current Status: ${order.status}', style: Theme.of(context).textTheme.titleSmall),
                    if (order.estimatedDeliveryTime != null)
                      Text(
                        'Estimated Delivery: ${DateFormat('MMM dd, hh:mm a').format(order.estimatedDeliveryTime!.toLocal())}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    if (order.assignedDelivererName != null) // NEW: Display assigned deliverer in details
                      Text('Assigned Deliverer: ${order.assignedDelivererName}', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Actions', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            // NEW: Directions button
            if (order.deliveryAddress.coordinates.lat != null && order.deliveryAddress.coordinates.lon != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.directions),
                  label: Text('Get Directions to Customer'),
                  onPressed: () => _openMaps(order.deliveryAddress.coordinates.lat, order.deliveryAddress.coordinates.lon),
                ),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: order.status,
              decoration: InputDecoration(
                labelText: 'Order Status',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: ['Waiting for Confirmation', 'In Progress', 'Fulfilled', 'Completed', 'Cancelled', 'Assigned']
                  .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  _updateOrderStatus(value);
                }
              },
            ),
            const SizedBox(height: 16),
            if (order.status == 'In Progress' || order.status == 'Waiting for Confirmation')
              TextFormField(
                controller: _estimatedTimeController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Set Estimated Delivery Time (Optional)',
                  prefixIcon: const Icon(Icons.access_time),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onTap: _pickEstimatedDeliveryTime,
              ),
            const SizedBox(height: 16),
            // NEW: Assign Deliverer Dropdown
            deliverersState.when(
              data: (deliverers) {
                // Add an option to unassign
                List<DropdownMenuItem<String>> delivererItems = [
                  const DropdownMenuItem(value: null, child: Text('Unassign Deliverer')),
                  ...deliverers.map((d) => DropdownMenuItem(
                    value: d.delivererId,
                    child: Text('${d.firstName} ${d.lastName} (${d.status})'),
                  )).toList(),
                ];
                return DropdownButtonFormField<String>(
                  // Use the potentially adjusted _selectedDelivererId here
                  value: _selectedDelivererId, 
                  decoration: InputDecoration(
                    labelText: 'Assign Deliverer',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: delivererItems,
                  onChanged: (value) {
                    setState(() {
                      _selectedDelivererId = value;
                    });
                    _assignDeliverer(value);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error loading deliverers: $e')),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.done_all),
                label: Text('Mark as Completed'),
                onPressed: order.status != 'Completed'
                    ? () => _updateOrderStatus('Completed')
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            if (order.status == 'Completed' || order.status == 'Fulfilled')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.star_rate),
                  label: Text('Rate User'),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      NavigationService.rateUser,
                      arguments: {'order': order},
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}