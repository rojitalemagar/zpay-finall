import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../routes.dart';
import '../state/auth_provider.dart';
import '../theme.dart';
import '../widgets/branding.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final auth = context.read<AuthProvider>();
    // Keep the splash on screen for a minimum, pleasant duration while the real
    // session-restore check runs in parallel instead of a fixed fake timer.
    await Future.wait([auth.bootstrap(), Future.delayed(const Duration(milliseconds: 900))]);
    if (!mounted) return;

    if (auth.isAuthenticated) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZPayLogo(size: 82),
              SizedBox(height: 18),
              Text('ZPay', style: TextStyle(color: AppColors.ink, fontSize: 34, fontWeight: FontWeight.w900)),
              SizedBox(height: 8),
              Text('Digital Wallet', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
              SizedBox(height: 42),
              SizedBox(height: 30, width: 30, child: CircularProgressIndicator(strokeWidth: 3)),
            ],
          ),
        ),
      ),
    );
  }
}
