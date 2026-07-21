import 'package:flutter/material.dart';
import '../routes.dart';
import '../theme.dart';
import '../widgets/branding.dart';
import '../widgets/layout.dart';

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ZPayScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          const Center(child: ZPayLogo(size: 72)),
          const SizedBox(height: 18),
          const Text('ZPay', textAlign: TextAlign.center, style: TextStyle(color: AppColors.ink, fontSize: 34, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text(
            'Welcome to your wallet',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          ElevatedButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.login), child: const Text('Login')),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.signup), child: const Text('Create Account')),
          const Spacer(),
        ],
      ),
    );
  }
}
