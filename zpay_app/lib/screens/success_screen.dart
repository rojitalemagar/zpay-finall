import 'package:flutter/material.dart';
import '../routes.dart';
import '../theme.dart';
import '../widgets/app_message.dart';
import '../widgets/layout.dart';

/// Shown after any completed payment (top-up, transfer, or bill payment) with the
/// real reference returned by the server.
class SuccessScreen extends StatelessWidget {
  const SuccessScreen({
    super.key,
    required this.title,
    required this.message,
    required this.reference,
    this.primaryActionLabel = 'Back to Home',
  });

  final String title;
  final String message;
  final String reference;
  final String primaryActionLabel;

  @override
  Widget build(BuildContext context) {
    return ZPayScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Container(
            width: 98,
            height: 98,
            decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: AppColors.success, size: 58),
          ),
          const SizedBox(height: 22),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.ink, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 16, height: 1.4, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Text(
            'Transaction ID\n$reference',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.ink, height: 1.55, fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => showAppMessage(context, 'Receipt download is out of scope for this demo build'),
            icon: const Icon(Icons.download_rounded),
            label: const Text('Download Receipt'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false),
            child: Text(primaryActionLabel),
          ),
        ],
      ),
    );
  }
}
