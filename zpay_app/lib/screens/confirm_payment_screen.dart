import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../services/transfer_service.dart';
import '../state/wallet_provider.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import 'success_screen.dart';

final NumberFormat _npr = NumberFormat('#,##0');

class ConfirmPaymentScreen extends StatefulWidget {
  const ConfirmPaymentScreen({
    super.key,
    required this.merchantPhone,
    required this.merchantName,
    required this.amountNpr,
    required this.note,
    required this.transferService,
  });

  final String merchantPhone;
  final String merchantName;
  final int amountNpr;
  final String note;
  final TransferService transferService;

  @override
  State<ConfirmPaymentScreen> createState() => _ConfirmPaymentScreenState();
}

class _ConfirmPaymentScreenState extends State<ConfirmPaymentScreen> {
  final _pinController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _pay(String pin) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final transaction = await widget.transferService.sendMoney(
        recipientPhone: widget.merchantPhone,
        amountNpr: widget.amountNpr,
        note: widget.note,
        pin: pin,
      );
      if (!mounted) return;
      await context.read<WalletProvider>().refresh();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SuccessScreen(
            title: 'Payment Successful',
            message: 'NPR ${_npr.format(widget.amountNpr)} paid to ${widget.merchantName}',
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
      title: 'Confirm Payment',
      leadingIcon: Icons.verified_rounded,
      children: [
        DetailTable(
          rows: [
            DetailRowData('Pay To', widget.merchantName),
            DetailRowData('Amount', 'NPR ${_npr.format(widget.amountNpr)}'),
            const DetailRowData('Fee', 'NPR 0'),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Enter ZPay PIN', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        PinCodeField(length: 4, controller: _pinController, autofocus: true, errorText: _errorMessage, onCompleted: _pay),
        const SizedBox(height: 26),
        ElevatedButton(
          onPressed: _isSubmitting ? null : () => _pay(_pinController.text),
          child: _isSubmitting
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Pay Now'),
        ),
      ],
    );
  }
}
