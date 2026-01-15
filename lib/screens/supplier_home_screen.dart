// amenities_supplier/screens/supplier_home_screen.dart (UPDATED)
import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Import updated Supplier model
import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
import 'package:amenities_supplier/providers/supplier_orders_provider.dart'; // For incoming orders
import 'package:amenities_supplier/screens/incoming_orders_screen.dart';
import 'package:amenities_supplier/screens/supplier_profile_screen.dart';
import 'package:amenities_supplier/screens/manage_deliverers_screen.dart'; // NEW: Import deliverers screen
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';


/// Supplier Home Screen (Dashboard)
class SupplierHomeScreen extends ConsumerStatefulWidget {
  const SupplierHomeScreen({super.key});

  @override
  _SupplierHomeScreenState createState() => _SupplierHomeScreenState();
}

class _SupplierHomeScreenState extends ConsumerState<SupplierHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final supplier = ref.watch(supplierAuthProvider);

    if (supplier == null) {
      // Handle case where supplier is not logged in (e.g., navigate to login)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, NavigationService.supplierLogin);
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<Widget> _screens = [
      _DashboardScreen(supplier: supplier),
      IncomingOrdersScreen(),
      _LocationsSummaryScreen(supplier: supplier), // New screen to select location for catalog
      ManageDeliverersScreen(), // NEW: Deliverers screen
      SupplierProfileScreen(),
    ];

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: 'Dashboard', // Translations could be added for this
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long),
            label: 'Orders', // Translations
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.location_on), // Changed icon for locations
            label: 'Locations', // Changed label
          ),
          BottomNavigationBarItem( // NEW: Deliverers Tab
            icon: const Icon(Icons.delivery_dining),
            label: 'Deliverers',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: 'Profile', // Translations
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

/// Dashboard for the supplier's home screen
class _DashboardScreen extends ConsumerWidget {
  final Supplier supplier;
  const _DashboardScreen({required this.supplier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = AppLocalizations.of(context)!;
    final incomingOrdersState = ref.watch(supplierOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Welcome Victoria, ${supplier.name}!',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(supplierAuthProvider.notifier).logout();
              Navigator.pushReplacementNamed(context, NavigationService.supplierLogin);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Amenity Type:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      supplier.category,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your Locations:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (supplier.locations.isEmpty)
                      Text(
                        'No locations added. Add one to manage your services.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: supplier.locations.take(2).map((loc) => Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: Text(
                            '• ${loc.locationName} (${loc.address.split(',').first})',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        )).toList(),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, NavigationService.manageLocations);
                        },
                        child: Text('Manage Locations'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Incoming Orders',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            incomingOrdersState.when(
              data: (orders) {
                final pendingOrders = orders.where((order) => order.status == 'Waiting for Confirmation' || order.status == 'In Progress').toList();
                if (pendingOrders.isEmpty) {
                  return Center(
                    child: Column(
                      children: [
                        Lottie.asset('assets/animations/no_data.json', height: 150), // Assuming you have a no_data.json
                        Text('No new orders at the moment.', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pendingOrders.take(3).length, // Show top 3 pending orders
                  itemBuilder: (context, index) {
                    final order = pendingOrders[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.receipt, color: Colors.blueAccent),
                        title: Text('Order #${order.orderId.substring(0, 8)}', style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text('${order.category} - ${order.userName} - Status: ${order.status}'),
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
            if (incomingOrdersState.value?.length != null && incomingOrdersState.value!.length > 3)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, NavigationService.incomingOrders);
                  },
                  child: Text('View All Orders'),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
              children: [
                _buildActionCard(
                  context,
                  icon: Icons.location_on,
                  label: 'Manage Locations',
                  onTap: () {
                    Navigator.pushNamed(context, NavigationService.manageLocations);
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.local_offer,
                  label: 'Manage Promotions',
                  onTap: () {
                    Navigator.pushNamed(context, NavigationService.managePromotions);
                  },
                ),
                 _buildActionCard( // NEW: Deliverers Card
                  context,
                  icon: Icons.delivery_dining,
                  label: 'Manage Deliverers',
                  onTap: () {
                    Navigator.pushNamed(context, NavigationService.manageDeliverers);
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.settings,
                  label: 'Profile Settings',
                  onTap: () {
                    Navigator.pushNamed(context, NavigationService.supplierProfile);
                  },
                ),
                // Removed direct "Manage Catalog" button from dashboard as it's now location-specific
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

/// New: Screen to show list of locations and navigate to their catalogs
class _LocationsSummaryScreen extends ConsumerWidget {
  final Supplier supplier;
  const _LocationsSummaryScreen({required this.supplier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Locations', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: supplier.locations.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('No locations added yet.', style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, NavigationService.manageLocations);
                    },
                    icon: const Icon(Icons.add_location_alt),
                    label: const Text('Add New Location'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: supplier.locations.length,
              itemBuilder: (context, index) {
                final location = supplier.locations[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const Icon(Icons.store, color: Colors.blueAccent),
                    title: Text(location.locationName, style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text(location.address),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        NavigationService.productCatalog,
                        arguments: {
                          'locationId': location.locationId,
                          'locationName': location.locationName,
                          'supplierCategory': supplier.category,
                        },
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, NavigationService.manageLocations);
        },
        child: const Icon(Icons.add_location_alt),
        tooltip: 'Manage Locations',
      ),
    );
  }
}