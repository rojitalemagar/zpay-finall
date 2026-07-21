import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../routes.dart';
import '../services/user_service.dart';
import '../state/auth_provider.dart';
import '../theme.dart';
import '../widgets/app_message.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import '../widgets/tiles.dart';
import 'change_pin_screen.dart';
import 'help_support_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editFullName(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final controller = TextEditingController(text: auth.user?.fullName ?? '');
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Personal Information'),
        content: AppTextField(label: 'Full Name', controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );

    if (newName == null || newName.isEmpty || !context.mounted) return;
    try {
      await context.read<UserService>().updateMe(fullName: newName);
      if (context.mounted) showAppMessage(context, 'Profile updated');
    } on ApiException catch (e) {
      if (context.mounted) showAppMessage(context, e.message, isError: true);
    }
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.auth, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return ZPayScrollPage(
      title: 'Profile',
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.primary,
            child: Text(
              _initials(user?.fullName ?? ''),
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 12),
          Text(user?.fullName ?? '', style: const TextStyle(color: AppColors.ink, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(user?.phone ?? '', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 22),
          ListActionTile(icon: Icons.badge_rounded, title: 'Personal Information', onTap: () => _editFullName(context)),
          const SizedBox(height: 10),
          ListActionTile(
            icon: Icons.account_balance_rounded,
            title: 'Bank Accounts',
            onTap: () => showAppMessage(context, 'Bank linking is out of scope for this demo build'),
          ),
          const SizedBox(height: 10),
          ListActionTile(
            icon: Icons.security_rounded,
            title: 'Change ZPay PIN',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePinScreen())),
          ),
          const SizedBox(height: 10),
          ListActionTile(
            icon: Icons.support_agent_rounded,
            title: 'Help & Support',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen())),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
