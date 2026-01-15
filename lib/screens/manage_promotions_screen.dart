// import 'package:amenities_supplier/l10n/app_localizations.dart';
// import 'package:amenities_supplier/models/supplier.dart';
// import 'package:amenities_supplier/models/supplier_models.dart';
// import 'package:amenities_supplier/providers/product_catalog_provider.dart';
// import 'package:amenities_supplier/providers/supplier_auth_provider.dart';
// import 'package:amenities_supplier/providers/supplier_profile_provider.dart';
// import 'package:amenities_supplier/services/mock_supplier_data_service.dart';
// import 'package:amenities_supplier/utilities/dialogs.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:intl/intl.dart'; // For date formatting
// import 'package:geolocator/geolocator.dart'; // For real geolocation, though still mocked for now

// /// Manage Promotions Screen (No changes needed, as promotions are supplier-level)
// class ManagePromotionsScreen extends ConsumerStatefulWidget {
//   const ManagePromotionsScreen({super.key});

//   @override
//   _ManagePromotionsScreenState createState() => _ManagePromotionsScreenState();
// }

// class _ManagePromotionsScreenState extends ConsumerState<ManagePromotionsScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ref.read(supplierProfileProvider.notifier).fetchSupplierProfile(); // To get existing promotions
//     });
//   }

//   Future<void> _showAddEditPromotionDialog({Promotion? promotionToEdit}) async {
//     final translations = AppLocalizations.of(context)!;
//     final TextEditingController _descriptionController = TextEditingController(text: promotionToEdit?.description ?? '');
//     DateTime? _selectedDate = promotionToEdit != null ? DateTime.parse(promotionToEdit.validUntil) : null;

//     await showDialog(
//       context: context,
//       builder: (BuildContext dialogContext) {
//         return AlertDialog(
//           title: Text(promotionToEdit == null ? 'Add New Promotion' : 'Edit Promotion'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextFormField(
//                 controller: _descriptionController,
//                 decoration: InputDecoration(labelText: 'Description'),
//                 validator: (value) => value!.isEmpty ? 'Description cannot be empty' : null,
//               ),
//               const SizedBox(height: 16),
//               ListTile(
//                 title: Text(
//                   _selectedDate == null
//                       ? 'Select Valid Until Date'
//                       : 'Valid Until: ${DateFormat('yyyy-MM-dd').format(_selectedDate!)}',
//                 ),
//                 trailing: const Icon(Icons.calendar_today),
//                 onTap: () async {
//                   final DateTime? picked = await showDatePicker(
//                     context: dialogContext,
//                     initialDate: _selectedDate ?? DateTime.now(),
//                     firstDate: DateTime.now(),
//                     lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
//                   );
//                   if (picked != null && picked != _selectedDate) {
//                     setState(() {
//                       _selectedDate = picked;
//                     });
//                   }
//                 },
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext),
//               child: Text(translations.cancel),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (_descriptionController.text.isEmpty || _selectedDate == null) {
//                   CustomDialogs.showErrorDialog(
//                     context: dialogContext,
//                     title: translations.error,
//                     content: 'Please fill all fields and select a date.',
//                   );
//                   return;
//                 }
//                 final newPromotion = Promotion(
//                   description: _descriptionController.text.trim(),
//                   validUntil: _selectedDate!.toIso8601String(),
//                 );
//                 try {
//                   final supplierId = ref.read(supplierAuthProvider)?.supplierId;
//                   if (supplierId == null) {
//                     throw Exception('Supplier not logged in.');
//                   }
//                   if (promotionToEdit == null) {
//                     await ref.read(mockSupplierDataServiceProvider).addPromotion(
//                           supplierId, newPromotion,
//                         );
//                   } else {
//                     await ref.read(mockSupplierDataServiceProvider).updatePromotion(
//                           supplierId, promotionToEdit.description, newPromotion,
//                         );
//                   }
//                   ref.read(supplierProfileProvider.notifier).fetchSupplierProfile(); // Refresh list
//                   Navigator.pop(dialogContext);
//                 } catch (e) {
//                   CustomDialogs.showErrorDialog(
//                     context: dialogContext,
//                     title: translations.error,
//                     content: e.toString(),
//                   );
//                 }
//               },
//               child: Text(translations.save),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _deletePromotion(String description) async {
//     final translations = AppLocalizations.of(context)!;
//     final confirm = await CustomDialogs.showConfirmationDialog(
//       context: context,
//       title: translations.confirmDeletion,
//       content: translations.confirmDeletePromotion,
//     );
//     if (confirm) {
//       try {
//         final supplierId = ref.read(supplierAuthProvider)?.supplierId;
//         if (supplierId == null) {
//           throw Exception('Supplier not logged in.');
//         }
//         await ref.read(mockSupplierDataServiceProvider).deletePromotion(
//               supplierId, description,
//             );
//         ref.read(supplierProfileProvider.notifier).fetchSupplierProfile(); // Refresh list
//       } catch (e) {
//         CustomDialogs.showErrorDialog(
//           context: context,
//           title: translations.error,
//           content: e.toString(),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final translations = AppLocalizations.of(context)!;
//     final supplierProfileState = ref.watch(supplierProfileProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Manage Promotions', style: Theme.of(context).textTheme.titleLarge),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Expanded(
//               child: supplierProfileState.when(
//                 data: (supplier) {
//                   if (supplier.promotions.isEmpty) {
//                     return Center(
//                       child: Text('No promotions added yet. Tap + to add one!', style: Theme.of(context).textTheme.bodyMedium),
//                     );
//                   }
//                   return ListView.builder(
//                     itemCount: supplier.promotions.length,
//                     itemBuilder: (context, index) {
//                       final promo = supplier.promotions[index];
//                       return Card(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         elevation: 2,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16.0),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 promo.description,
//                                 style: Theme.of(context).textTheme.titleMedium,
//                               ),
//                               const SizedBox(height: 8),
//                               Text(
//                                 'Valid Until: ${DateFormat('yyyy-MM-dd').format(DateTime.parse(promo.validUntil))}',
//                                 style: Theme.of(context).textTheme.bodyMedium,
//                               ),
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.end,
//                                 children: [
//                                   IconButton(
//                                     icon: const Icon(Icons.edit, color: Colors.blue),
//                                     onPressed: () => _showAddEditPromotionDialog(promotionToEdit: promo),
//                                   ),
//                                   IconButton(
//                                     icon: const Icon(Icons.delete, color: Colors.red),
//                                     onPressed: () => _deletePromotion(promo.description),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//                 loading: () => const Center(child: CircularProgressIndicator()),
//                 error: (e, s) => Center(child: Text('Error: $e')),
//               ),
//             ),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 icon: const Icon(Icons.add),
//                 label: Text('Add New Promotion'),
//                 onPressed: _showAddEditPromotionDialog,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
