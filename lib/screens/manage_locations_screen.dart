import 'package:amenities_supplier/models/supplier.dart';
import 'package:amenities_supplier/models/supplier_models.dart';
import 'package:amenities_supplier/providers/product_catalog_provider.dart';
import 'package:amenities_supplier/providers/supplier_profile_provider.dart';
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart'; // For real geolocation, though still mocked for now

extension StringExtension on String {
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '').join(' ');
  }
}

/// Manage Locations Screen (Formerly SetLocationScreen)
class ManageLocationsScreen extends ConsumerStatefulWidget {
  const ManageLocationsScreen({super.key});

  @override
  _ManageLocationsScreenState createState() => _ManageLocationsScreenState();
}

class _ManageLocationsScreenState extends ConsumerState<ManageLocationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(supplierProfileProvider.notifier).fetchSupplierProfile();
    });
  }

  Future<void> _showAddEditLocationDialog({SupplierLocation? locationToEdit}) async {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController _nameController = TextEditingController(text: locationToEdit?.locationName ?? '');
    final TextEditingController _addressController = TextEditingController(text: locationToEdit?.address ?? '');
    final TextEditingController _latController = TextEditingController(text: locationToEdit?.coordinates.lat.toString() ?? '');
    final TextEditingController _lonController = TextEditingController(text: locationToEdit?.coordinates.lon.toString() ?? '');

    Coordinates? _tempCoordinates = locationToEdit?.coordinates;

    final dialogContext = context;

    await showDialog(
     context: dialogContext, // Use the stored context
    builder: (BuildContext builderContext) {
        return AlertDialog(
          title: Text(locationToEdit == null ? 'Add New Location' : 'Edit Location'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Location Name'),
                    validator: (value) => value!.isEmpty ? 'Location name is required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                    validator: (value) => value!.isEmpty ? 'Address is required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _latController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Latitude'),
                    validator: (value) => value!.isEmpty || double.tryParse(value) == null ? 'Valid latitude required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _lonController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Longitude'),
                    validator: (value) => value!.isEmpty || double.tryParse(value) == null ? 'Valid longitude required' : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.my_location),
                    label: const Text('Use Current Location'),
                    onPressed: () async {
                      try {
                        final Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
                        setState(() {
                          _latController.text = position.latitude.toString();
                          _lonController.text = position.longitude.toString();
                          _tempCoordinates = Coordinates(lat: position.latitude, lon: position.longitude);
                        });
                        // Optional: Use geocoding to fill address, city, country
                        // List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
                        // if (placemarks.isNotEmpty) {
                        //   _addressController.text = placemarks.first.street ?? '';
                        //   _cityController.text = placemarks.first.locality ?? '';
                        //   _countryController.text = placemarks.first.country ?? '';
                        // }
                      } catch (e) {
                        CustomDialogs.showErrorDialog(
                          context: builderContext,
                          title: 'Error',
                          content: 'Failed to get current location',
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(builderContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  _tempCoordinates = Coordinates(
                    lat: double.parse(_latController.text),
                    lon: double.parse(_lonController.text),
                  );

                  try {
                    if (locationToEdit == null) {
                      await ref.read(supplierProfileProvider.notifier).addLocation(
                            locationName: _nameController.text.trim(),
                            address: _addressController.text.trim(),
                            coordinates: _tempCoordinates!,
                            productCatalog: [], // Empty for new locations; catalog added separately
                          );
                    } else {
                      await ref.read(supplierProfileProvider.notifier).updateLocation(
                            locationId: locationToEdit.locationId,
                            locationName: _nameController.text.trim(),
                            address: _addressController.text.trim(),
                            coordinates: _tempCoordinates!,
                            productCatalog: locationToEdit.productCatalog.map((item) => item.toJson()).toList(),
                          );
                    }
                    Navigator.pop(builderContext);
                  } catch (e) {
                    CustomDialogs.showErrorDialog(
                      context: builderContext,
                      title: 'Error',
                      content: e.toString(),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    // Dispose controllers to prevent memory leaks
    _nameController.dispose();
    _addressController.dispose();
    _latController.dispose();
    _lonController.dispose();
  }

  Future<void> _deleteLocation(String locationId) async {
    final confirm = await CustomDialogs.showConfirmationDialog(
      context: context,
      title: 'Confirm Deletion',
      content: 'Are you sure you want to delete this location and its catalog?',
    );
    if (confirm) {
      try {
        await ref.read(supplierProfileProvider.notifier).deleteLocation(locationId);
      } catch (e) {
        CustomDialogs.showErrorDialog(
          context: context,
          title: 'Error',
          content: e.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final supplierProfileState = ref.watch(supplierProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Locations', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: supplierProfileState.when(
                data: (supplier) {
                  if (supplier.locations.isEmpty) {
                    return const Center(
                      child: Text('No locations added yet. Add your first location!', style: TextStyle(fontSize: 16)),
                    );
                  }
                  return ListView.builder(
                    itemCount: supplier.locations.length,
                    itemBuilder: (context, index) {
                      final location = supplier.locations[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ExpansionTile(
                          title: Text(location.locationName, style: Theme.of(context).textTheme.titleMedium),
                          subtitle: Text('${location.address}, ${location.coordinates.lat}, ${location.coordinates.lon}'),
                          childrenPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                          children: [
                            const Divider(),
                            ListTile(
                              title: const Text('View/Manage Catalog'),
                              leading: const Icon(Icons.inventory_2),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _showAddEditLocationDialog(locationToEdit: location),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteLocation(location.locationId),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(child: Text('Error: $e')),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_location_alt),
                label: const Text('Add New Location'),
                onPressed: () => _showAddEditLocationDialog(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}