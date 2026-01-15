// amenities_supplier/screens/incoming_orders_screen.dart (UPDATED)
import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/models/supplier.dart';
import 'package:amenities_supplier/models/supplier_models.dart';
import 'package:amenities_supplier/providers/product_catalog_provider.dart';
import 'package:amenities_supplier/providers/supplier_orders_provider.dart';
import 'package:amenities_supplier/providers/supplier_profile_provider.dart';
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:geolocator/geolocator.dart'; // For real geolocation, though still mocked for now

/// Incoming Orders Screen (No changes needed, as this fetches all orders for the supplier)
class IncomingOrdersScreen extends ConsumerStatefulWidget {
  const IncomingOrdersScreen({super.key});

  @override
  _IncomingOrdersScreenState createState() => _IncomingOrdersScreenState();
}

class _IncomingOrdersScreenState extends ConsumerState<IncomingOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(supplierOrdersProvider.notifier).fetchSupplierOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final ordersState = ref.watch(supplierOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Incoming Orders', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: ordersState.when(
        data: (orders) {
          if (orders.isEmpty) {
            return Center(child: Text('No orders yet!', style: Theme.of(context).textTheme.bodyMedium));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: const Icon(Icons.receipt, color: Colors.blueAccent),
                  title: Text('Order #${order.orderId.substring(0, 8)} (${order.category})', style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('User: ${order.userName}'),
                      Text('Status: ${order.status}'),
                      if (order.assignedDelivererName != null) // NEW: Display assigned deliverer
                        Text('Assigned to: ${order.assignedDelivererName}'),
                      if (order.estimatedDeliveryTime != null)
                        Text('Est. Delivery: ${DateFormat('MMM dd, hh:mm a').format(order.estimatedDeliveryTime!.toLocal())}'),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      NavigationService.supplierOrderDetails,
                      arguments: {'orderId': order.orderId},
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error loading orders: $e')),
      ),
    );
  }
}