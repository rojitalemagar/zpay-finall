import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../services/wallet_service.dart';
import '../state/wallet_provider.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';
import '../widgets/tiles.dart';
import 'add_money_confirm_screen.dart';

final NumberFormat _npr = NumberFormat('#,##0');

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final _amountController = TextEditingController();
  String _source = topupSources.first;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _continue() {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount < 10) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Invalid amount'),
          content: const Text('Enter an amount of at least NPR 10.'),
          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('OK'))],
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddMoneyConfirmScreen(amountNpr: amount, source: _source, walletService: context.read<WalletService>()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = context.watch<WalletProvider>().summary?.balanceNpr ?? 0;
    return FormPage(
      title: 'Add Money',
      children: [
        AmountSummary(title: 'Current Balance', amount: 'NPR ${_npr.format(balance)}', icon: Icons.account_balance_wallet_rounded),
        const SizedBox(height: 18),
        AppTextField(label: 'Enter Amount', controller: _amountController, prefixText: 'NPR ', keyboardType: TextInputType.number),
        const SizedBox(height: 18),
        const Text('Select Source', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        ...topupSources.map(
          (source) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SourceOptionTile(title: source, selected: _source == source, onTap: () => setState(() => _source = source)),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _continue, child: const Text('Add Money')),
      ],
    );
  }
}
