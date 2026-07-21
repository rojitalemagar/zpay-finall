import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../services/wallet_service.dart';
import '../state/wallet_provider.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import 'success_screen.dart';

final NumberFormat _npr = NumberFormat('#,##0');

class AddMoneyConfirmScreen extends StatefulWidget {
  const AddMoneyConfirmScreen({super.key, required this.amountNpr, required this.source, required this.walletService});

  final int amountNpr;
  final String source;
  final WalletService walletService;

  @override
  State<AddMoneyConfirmScreen> createState() => _AddMoneyConfirmScreenState();
}

class _AddMoneyConfirmScreenState extends State<AddMoneyConfirmScreen> {
  final _pinController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _confirm(String pin) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final transaction = await widget.walletService.topup(amountNpr: widget.amountNpr, source: widget.source, pin: pin);
      if (!mounted) return;
      await context.read<WalletProvider>().refresh();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SuccessScreen(
            title: 'Money Added',
            message: 'NPR ${_npr.format(widget.amountNpr)} added from ${widget.source}',
            reference: transaction.reference,
          ),
        ),
      );
    } on ApiException catch (e) {
      _pinController.clear();
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Confirm Add Money',
      leadingIcon: Icons.add_card_rounded,
      children: [
        DetailTable(
          rows: [
            DetailRowData('Amount', 'NPR ${_npr.format(widget.amountNpr)}'),
            DetailRowData('Source', widget.source),
            const DetailRowData('Fee', 'NPR 0'),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Enter PIN', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        PinCodeField(length: 4, controller: _pinController, autofocus: true, errorText: _errorMessage, onCompleted: _confirm),
        const SizedBox(height: 26),
        ElevatedButton(
          onPressed: _isSubmitting ? null : () => _confirm(_pinController.text),
          child: _isSubmitting
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Confirm'),
        ),
      ],
    );
  }
}
