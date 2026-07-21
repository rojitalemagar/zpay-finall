import 'models/user.dart';

/// Route names for screens that take no constructor arguments. Screens that need
/// data (recipient, biller, amount, etc.) are pushed directly with
/// `Navigator.push(MaterialPageRoute(...))` instead of being listed here, since
/// Flutter's named-route table doesn't carry typed arguments cleanly.
class AppRoutes {
  AppRoutes._();

  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String signup = '/signup';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String pin = '/pin';
  static const String home = '/home';
  static const String scan = '/scan';
  static const String sendMoney = '/send-money';
  static const String addMoney = '/add-money';
  static const String bills = '/bills';
  static const String help = '/help';
}

/// After registering, logging in, verifying OTP, or setting a PIN, this decides
/// where the user should land next based on what's actually still missing on
/// their account instead of always replaying the full onboarding sequence.
String nextOnboardingRoute(ZPayUser user) {
  if (!user.phoneVerified) return AppRoutes.otp;
  if (!user.hasPin) return AppRoutes.pin;
  return AppRoutes.home;
}
