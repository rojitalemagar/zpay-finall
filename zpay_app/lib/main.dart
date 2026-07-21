import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/session_storage.dart';
import 'routes.dart';
import 'screens/add_money_screen.dart';
import 'screens/app_shell.dart';
import 'screens/auth_choice_screen.dart';
import 'screens/create_pin_screen.dart';
import 'screens/help_support_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/pay_bills_screen.dart';
import 'screens/scan_qr_screen.dart';
import 'screens/send_money_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/bills_service.dart';
import 'services/rewards_service.dart';
import 'services/transfer_service.dart';
import 'services/user_service.dart';
import 'services/wallet_service.dart';
import 'state/auth_provider.dart';
import 'state/wallet_provider.dart';
import 'theme.dart';

void main() {
  runApp(const ZPayApp());
}

class ZPayApp extends StatelessWidget {
  /// Every service defaults to its real HTTP-backed implementation; tests pass
  /// in-memory fakes here instead so widget tests never touch the network or a
  /// platform secure-storage channel.
  const ZPayApp({
    super.key,
    this.apiClient,
    this.sessionStorage,
    this.authService,
    this.walletService,
    this.transferService,
    this.billsService,
    this.rewardsService,
    this.userService,
  });

  final ApiClient? apiClient;
  final SessionStorage? sessionStorage;
  final AuthService? authService;
  final WalletService? walletService;
  final TransferService? transferService;
  final BillsService? billsService;
  final RewardsService? rewardsService;
  final UserService? userService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(create: (_) => apiClient ?? ApiClient()),
        Provider<SessionStorage>(create: (_) => sessionStorage ?? SecureSessionStorage()),
        Provider<AuthService>(create: (context) => authService ?? HttpAuthService(context.read<ApiClient>())),
        Provider<WalletService>(create: (context) => walletService ?? HttpWalletService(context.read<ApiClient>())),
        Provider<TransferService>(
          create: (context) => transferService ?? HttpTransferService(context.read<ApiClient>()),
        ),
        Provider<BillsService>(create: (context) => billsService ?? HttpBillsService(context.read<ApiClient>())),
        Provider<RewardsService>(
          create: (context) => rewardsService ?? HttpRewardsService(context.read<ApiClient>()),
        ),
        Provider<UserService>(create: (context) => userService ?? HttpUserService(context.read<ApiClient>())),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            authService: context.read<AuthService>(),
            sessionStorage: context.read<SessionStorage>(),
            apiClient: context.read<ApiClient>(),
          ),
        ),
        ChangeNotifierProvider<WalletProvider>(
          create: (context) => WalletProvider(walletService: context.read<WalletService>()),
        ),
      ],
      child: MaterialApp(
        title: 'ZPay',
        debugShowCheckedModeBanner: false,
        theme: buildZPayTheme(),
        routes: {
          AppRoutes.onboarding: (_) => const OnboardingScreen(),
          AppRoutes.auth: (_) => const AuthChoiceScreen(),
          AppRoutes.signup: (_) => const SignUpScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.otp: (_) => const OtpScreen(),
          AppRoutes.pin: (_) => const CreatePinScreen(),
          AppRoutes.home: (_) => const AppShell(),
          AppRoutes.scan: (_) => const ScanQrScreen(),
          AppRoutes.sendMoney: (_) => const SendMoneyScreen(),
          AppRoutes.addMoney: (_) => const AddMoneyScreen(),
          AppRoutes.bills: (_) => const PayBillsScreen(),
          AppRoutes.help: (_) => const HelpSupportScreen(),
        },
        home: const SplashScreen(),
      ),
    );
  }
}
