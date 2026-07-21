import 'package:flutter/material.dart';
import '../core/api_exception.dart';
import '../models/wallet_summary.dart';
import '../services/transfer_service.dart';
import '../widgets/app_message.dart';
import '../widgets/async_state.dart';
import '../widgets/cards.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import 'confirm_payment_screen.dart';

class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({super.key, required this.merchantPhone, required this.transferService});

  final String merchantPhone;
  final TransferService transferService;

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController(text: 'Payment');

  RecipientPreview? _merchant;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMerchant();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadMerchant() async {
    setState(() => _error = null);
    try {
      final merchant = await widget.transferService.lookupRecipient(widget.merchantPhone);
      if (mounted) setState(() => _merchant = merchant);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _continue() {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount < 10) {
      showAppMessage(context, 'Enter a valid amount (minimum NPR 10)', isError: true);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmPaymentScreen(
          merchantPhone: widget.merchantPhone,
          merchantName: _merchant!.fullName,
          amountNpr: amount,
          note: _noteController.text.trim(),
          transferService: widget.transferService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Payment Details',
      children: [
        if (_error != null)
          InlineErrorView(message: _error!, onRetry: _loadMerchant)
        else if (_merchant == null)
          const LoadingView()
        else ...[
          DetailTable(rows: [DetailRowData('Merchant Name', _merchant!.fullName), DetailRowData('Merchant ID', _merchant!.phone)]),
          const SizedBox(height: 18),
          AppTextField(
            label: 'Enter Amount',
            controller: _amountController,
            prefixText: 'NPR ',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Remarks (Optional)', controller: _noteController),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _continue, child: const Text('Continue')),
        ],
      ],
    );
  }
}
