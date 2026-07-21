import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../routes.dart';
import '../state/auth_provider.dart';
import '../theme.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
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
      final auth = context.read<AuthProvider>();
      await auth.setPin(_pinController.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Create ZPay PIN',
      leadingIcon: Icons.lock_rounded,
      subtitle: 'Use this PIN for payments and wallet security.',
      children: [
        const Text('Create PIN', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        PinCodeField(length: 4, controller: _pinController, autofocus: true, onCompleted: (_) => _maybeSubmit()),
        const SizedBox(height: 22),
        const Text('Confirm PIN', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        PinCodeField(
          length: 4,
          controller: _confirmController,
          errorText: _errorMessage,
          onCompleted: (_) => _maybeSubmit(),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _maybeSubmit,
          child: _isSubmitting
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Continue'),
        ),
      ],
    );
  }
}
