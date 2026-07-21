import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../routes.dart';
import '../state/auth_provider.dart';
import '../theme.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final auth = context.read<AuthProvider>();
      await auth.login(identifier: _identifierController.text.trim(), password: _passwordController.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, nextOnboardingRoute(auth.user!), (route) => false);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Login',
      formKey: _formKey,
      children: [
        if (_errorMessage != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(_errorMessage!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 12),
        ],
        AppTextField(
          label: 'Phone Number / Email',
          controller: _identifierController,
          textInputAction: TextInputAction.next,
          validator: (value) => (value == null || value.trim().length < 3) ? 'Enter your phone number or email' : null,
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Password',
          controller: _passwordController,
          obscureText: true,
          textInputAction: TextInputAction.done,
          validator: (value) => (value == null || value.isEmpty) ? 'Enter your password' : null,
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Login'),
        ),
        const SizedBox(height: 12),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.center,
            children: [
              const Text('New user?', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.signup),
                child: const Text('Create Account'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
