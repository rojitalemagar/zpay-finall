import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../models/biller.dart';
import '../services/bills_service.dart';
import '../state/wallet_provider.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import 'success_screen.dart';

final NumberFormat _npr = NumberFormat('#,##0');
final DateFormat _dueDateFormat = DateFormat('d MMM yyyy');

class BillDetailsScreen extends StatefulWidget {
  const BillDetailsScreen({super.key, required this.billDue, required this.billsService});

  final BillDue billDue;
  final BillsService billsService;

  @override
  State<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends State<BillDetailsScreen> {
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
      final transaction = await widget.billsService.payBill(
        billerId: widget.billDue.biller.id,
        customerId: widget.billDue.customerId,
        amountNpr: widget.billDue.dueAmountNpr,
        pin: pin,
      );
      if (!mounted) return;
      await context.read<WalletProvider>().refresh();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SuccessScreen(
            title: 'Bill Paid',
            message: '${widget.billDue.biller.name} bill of NPR ${_npr.format(widget.billDue.dueAmountNpr)} paid',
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
      title: 'Bill Details',
      leadingIcon: Icons.receipt_rounded,
      children: [
        DetailTable(
          rows: [
            DetailRowData('Bill Type', widget.billDue.biller.name),
            DetailRowData('Customer ID', widget.billDue.customerId),
            DetailRowData('Due Amount', 'NPR ${_npr.format(widget.billDue.dueAmountNpr)}'),
            DetailRowData('Due Date', _dueDateFormat.format(widget.billDue.dueDate)),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Enter PIN', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        PinCodeField(length: 4, controller: _pinController, autofocus: true, errorText: _errorMessage, onCompleted: _pay),
        const SizedBox(height: 26),
        ElevatedButton(
          onPressed: _isSubmitting ? null : () => _pay(_pinController.text),
          child: _isSubmitting
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Pay Bill'),
        ),
      ],
    );
  }
}
