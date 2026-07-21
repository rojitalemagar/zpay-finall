import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../services/transfer_service.dart';
import '../theme.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import 'payment_details_screen.dart';

class ScanQrScreen extends StatelessWidget {
  const ScanQrScreen({super.key});

  void _openPaymentDetails(BuildContext context, String merchantPhone) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentDetailsScreen(merchantPhone: merchantPhone, transferService: context.read<TransferService>()),
      ),
    );
  }

  Future<void> _enterMerchantIdManually(BuildContext context) async {
    final controller = TextEditingController();
    final merchantPhone = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Enter Merchant ID'),
        content: AppTextField(label: 'Merchant Phone / ID', controller: controller, keyboardType: TextInputType.phone),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Continue')),
        ],
      ),
    );
    if (merchantPhone != null && merchantPhone.isNotEmpty && context.mounted) {
      _openPaymentDetails(context, merchantPhone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Scan QR',
      children: [
        GestureDetector(
          // There's no camera integration in scope, so tapping the frame simulates a
          // successful scan of the seeded demo merchant and looks that merchant up
          // for real via the transfer/lookup endpoint.
          onTap: () => _openPaymentDetails(context, demoMerchantPhone),
          child: Container(
            height: 280,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.qr_code_2_rounded, size: 82, color: AppColors.primary),
                  SizedBox(height: 14),
                  Text('Tap to simulate scanning the demo merchant QR', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => _enterMerchantIdManually(context),
          icon: const Icon(Icons.keyboard_rounded),
          label: const Text('Enter Merchant ID Manually'),
        ),
      ],
    );
  }
}
