import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../services/transfer_service.dart';
import '../widgets/app_message.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import 'send_confirm_screen.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isLookingUp = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate() || _isLookingUp) return;
    setState(() => _isLookingUp = true);
    try {
      final transferService = context.read<TransferService>();
      final recipient = await transferService.lookupRecipient(_phoneController.text.trim());
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SendConfirmScreen(
            recipientName: recipient.fullName,
            recipientPhone: recipient.phone,
            amountNpr: int.parse(_amountController.text.trim()),
            note: _messageController.text.trim(),
            transferService: transferService,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) showAppMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _isLookingUp = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Send Money',
      formKey: _formKey,
      children: [
        AppTextField(
          label: 'Receiver Phone Number',
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
          validator: (value) =>
              (value == null || !RegExp(r'^9[678]\d{8}$').hasMatch(value)) ? 'Enter a valid 10-digit phone number' : null,
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Amount',
          controller: _amountController,
          prefixText: 'NPR ',
          keyboardType: TextInputType.number,
          validator: (value) {
            final amount = int.tryParse(value ?? '');
            return (amount == null || amount < 10) ? 'Enter at least NPR 10' : null;
          },
        ),
        const SizedBox(height: 12),
        AppTextField(label: 'Message (Optional)', controller: _messageController),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _isLookingUp ? null : _continue,
          child: _isLookingUp
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Continue'),
        ),
      ],
    );
  }
}
