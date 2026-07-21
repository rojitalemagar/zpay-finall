import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/app_message.dart';
import '../widgets/layout.dart';
import '../widgets/tiles.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final problems = [
      ('Payment Failed', Icons.error_outline_rounded),
      ('Money Not Received', Icons.hourglass_bottom_rounded),
      ('Account Verification', Icons.verified_user_rounded),
      ('Forgot PIN', Icons.lock_reset_rounded),
      ('Contact Support', Icons.support_agent_rounded),
    ];

    return ZPayScrollPage(
      title: 'Help & Support',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('What problem are you facing?', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          for (final problem in problems) ...[
            ListActionTile(
              icon: problem.$2,
              title: problem.$1,
              onTap: () => showAppMessage(context, '${problem.$1} support request submitted'),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
