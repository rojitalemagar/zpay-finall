import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../state/auth_provider.dart';
import '../theme.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _maybeSubmit() async {
    if (_pinController.text.length != 4 || _confirmController.text.length != 4 || _isSubmitting) return;
    if (_pinController.text != _confirmController.text) {
      setState(() => _errorMessage = 'PINs do not match');
      _confirmController.clear();
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await context.read<AuthProvider>().setPin(_pinController.text);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ZPay PIN updated')));
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Change ZPay PIN',
      leadingIcon: Icons.security_rounded,
      subtitle: 'Choose a new 4-digit PIN for wallet payments.',
      children: [
        const Text('New PIN', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        PinCodeField(length: 4, controller: _pinController, autofocus: true, onCompleted: (_) => _maybeSubmit()),
        const SizedBox(height: 22),
        const Text('Confirm New PIN', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        PinCodeField(length: 4, controller: _confirmController, errorText: _errorMessage, onCompleted: (_) => _maybeSubmit()),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _maybeSubmit,
          child: _isSubmitting
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Update PIN'),
        ),
      ],
    );
  }
}
