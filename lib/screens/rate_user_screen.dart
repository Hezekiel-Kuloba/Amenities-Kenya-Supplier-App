import 'package:amenities_supplier/l10n/app_localizations.dart';
import 'package:amenities_supplier/models/supplier_models.dart';
import 'package:amenities_supplier/providers/supplier_orders_provider.dart';
import 'package:amenities_supplier/providers/supplier_profile_provider.dart';
import 'package:amenities_supplier/utilities/dialogs.dart';
import 'package:amenities_supplier/utilities/navigation_service.dart';
import 'package:amenities_supplier/widgets/order_item_widget.dart'; // Re-use from user app
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';


/// Rate User Screen (No changes needed)
class RateUserScreen extends ConsumerStatefulWidget {
  final SupplierOrder order;

  const RateUserScreen({super.key, required this.order});

  @override
  _RateUserScreenState createState() => _RateUserScreenState();
}

class _RateUserScreenState extends ConsumerState<RateUserScreen> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_rating == 0) {
      CustomDialogs.showErrorDialog(
        context: context,
        title: AppLocalizations.of(context)!.error,
        content: 'Please select a rating.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref.read(supplierOrdersProvider.notifier).rateUser(
            widget.order.userId,
            _rating,
            _commentController.text.trim(),
          );
      if (mounted) {
        CustomDialogs.showSuccessDialog(
          context: context,
          title: AppLocalizations.of(context)!.success,
          content: 'User rated successfully!',
        ).then((_) => Navigator.popUntil(
              context,
              ModalRoute.withName(NavigationService.supplierHome), // Go back to supplier home
            ));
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text('Rate User: ${widget.order.userName}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rating for Order #${widget.order.orderId.substring(0, 8)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber, // Using amber for stars
                    size: 40.0,
                  ),
                  onPressed: () => setState(() => _rating = index + 1),
                );
              }),
            ),
            const SizedBox(height: 16.0),
            Text(
              'Comment (Optional)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8.0),
            TextField(
              controller: _commentController,
              decoration: InputDecoration(
                hintText: 'Enter your comments about the user...',
                border: const OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24.0),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRating,
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(translations.submitRating),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

