import 'package:flutter/material.dart';
import '../core/api_exception.dart';
import '../models/biller.dart';
import '../services/bills_service.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import 'bill_details_screen.dart';

class BillLookupScreen extends StatefulWidget {
  const BillLookupScreen({super.key, required this.biller, required this.billsService});

  final Biller biller;
  final BillsService billsService;

  @override
  State<BillLookupScreen> createState() => _BillLookupScreenState();
}

class _BillLookupScreenState extends State<BillLookupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerIdController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _customerIdController.dispose();
    super.dispose();
  }

  Future<void> _checkBill() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      final due = await widget.billsService.lookupDue(
        billerId: widget.biller.id,
        customerId: _customerIdController.text.trim(),
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BillDetailsScreen(billDue: due, billsService: widget.billsService)),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: '${widget.biller.name} Payment',
      leadingIcon: widget.biller.iconData,
      formKey: _formKey,
      children: [
        AppTextField(
          label: 'Customer / Account ID',
          controller: _customerIdController,
          validator: (value) => (value == null || value.trim().length < 2) ? 'Enter your customer or account ID' : null,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _isLoading ? null : _checkBill,
          child: _isLoading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Check Bill'),
        ),
      ],
    );
  }
}
