
// amenities_supplier/screens/manage_deliverers_screen.dart (NEW FILE)
import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/providers/deliverer.dart';
import 'package:amenities_supplier/screens/manage_locations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen to view deliverer information for a supplier.
class ManageDeliverersScreen extends ConsumerStatefulWidget {
  const ManageDeliverersScreen({super.key});

  @override
  _ManageDeliverersScreenState createState() => _ManageDeliverersScreenState();
}

class _ManageDeliverersScreenState extends ConsumerState<ManageDeliverersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(deliverersProvider.notifier).fetchDeliverers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final deliverersState = ref.watch(deliverersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Deliverers', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: deliverersState.when(
        data: (deliverers) {
          if (deliverers.isEmpty) {
            return Center(
              child: Text('No deliverers found for this supplier.', style: Theme.of(context).textTheme.bodyMedium),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: deliverers.length,
            itemBuilder: (context, index) {
              final deliverer = deliverers[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${deliverer.firstName} ${deliverer.lastName}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text('Email: ${deliverer.email}', style: Theme.of(context).textTheme.bodyMedium),
                      Text('Phone: ${deliverer.phoneNumber}', style: Theme.of(context).textTheme.bodyMedium),
                      Text('Status: ${deliverer.status.replaceAll('_', ' ').toTitleCase()}', style: Theme.of(context).textTheme.bodyMedium),
                      if (deliverer.currentLocation != null)
                        Text('Current Location: Lat ${deliverer.currentLocation!.lat.toStringAsFixed(4)}, Lon ${deliverer.currentLocation!.lon.toStringAsFixed(4)}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error loading deliverers: $e')),
      ),
    );
  }
}