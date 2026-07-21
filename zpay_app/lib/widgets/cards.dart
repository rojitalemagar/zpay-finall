import 'package:flutter/material.dart';
import '../theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(padding: padding, child: child));
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w900));
  }
}

class DetailRowData {
  const DetailRowData(this.label, this.value);

  final String label;
  final String value;
}

class DetailTable extends StatelessWidget {
  const DetailTable({super.key, required this.rows});

  final List<DetailRowData> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(rows[index].label, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    rows[index].value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            if (index != rows.length - 1) Divider(height: 24, color: Colors.black.withValues(alpha: 0.08)),
          ],
        ],
      ),
    );
  }
}

class AmountSummary extends StatelessWidget {
  const AmountSummary({super.key, required this.title, required this.amount, required this.icon});

  final String title;
  final String amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(amount, style: const TextStyle(color: AppColors.ink, fontSize: 22, fontWeight: FontWeight.w900)),
            ],
          ),
        ],
      ),
    );
  }
}

class MoneyProgress extends StatelessWidget {
  const MoneyProgress({super.key, required this.label, required this.valueLabel, required this.value, required this.color});

  final String label;
  final String valueLabel;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800))),
            Text(valueLabel, style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            minHeight: 10,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
      ],
    );
  }
}
