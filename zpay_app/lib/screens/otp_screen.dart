import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../routes.dart';
import '../state/auth_provider.dart';
import '../theme.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeController = TextEditingController();

  bool _isVerifying = false;
  bool _isSendingCode = false;
  String? _errorMessage;
  String? _devCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestCode());
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    setState(() => _isSendingCode = true);
    try {
      final code = await context.read<AuthProvider>().sendOtp();
      if (mounted) setState(() => _devCode = code);
    } on ApiException catch (e) {
      if (mounted) showDialogMessage(e.message);
    } finally {
      if (mounted) setState(() => _isSendingCode = false);
    }
  }

  void showDialogMessage(String message) {
    setState(() => _errorMessage = message);
  }

  Future<void> _verify(String code) async {
    if (_isVerifying) return;
    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      await auth.verifyOtp(code);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, nextOnboardingRoute(auth.user!));
    } on ApiException catch (e) {
      _codeController.clear();
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Verify Your Number',
      leadingIcon: Icons.sms_rounded,
      subtitle: 'Enter the 6-digit code sent to your phone number.',
      children: [
        if (_devCode != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Text(
              'No SMS provider is configured for this demo build, so here is the code: $_devCode',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
        ],
        PinCodeField(length: 6, controller: _codeController, autofocus: true, errorText: _errorMessage, onCompleted: _verify),
        const SizedBox(height: 16),
        TextButton(onPressed: _isSendingCode ? null : _requestCode, child: const Text('Resend Code')),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _isVerifying ? null : () => _verify(_codeController.text),
          child: _isVerifying
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Verify'),
        ),
      ],
    );
  }
}
