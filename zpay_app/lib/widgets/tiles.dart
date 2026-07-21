import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/wallet_transaction.dart';
import '../theme.dart';
import 'cards.dart';

class ActionTile extends StatelessWidget {
  const ActionTile({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.ink, fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ListActionTile extends StatelessWidget {
  const ListActionTile({super.key, required this.icon, required this.title, required this.onTap, this.trailingText});

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800))),
              if (trailingText != null) ...[
                Text(trailingText!, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
                const SizedBox(width: 8),
              ],
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class SourceOptionTile extends StatelessWidget {
  const SourceOptionTile({super.key, required this.title, required this.selected, required this.onTap});

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? AppColors.primary : Colors.black.withValues(alpha: 0.08), width: selected ? 1.4 : 1),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800))),
            ],
          ),
        ),
      ),
    );
  }
}

class AchievementTile extends StatelessWidget {
  const AchievementTile({super.key, required this.icon, required this.title, required this.subtitle, required this.unlocked});

  final IconData icon;
  final String title;
  final String subtitle;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final color = unlocked ? AppColors.primary : AppColors.muted;
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_rounded, color: color),
        ],
      ),
    );
  }
}

class RewardChallengeCard extends StatelessWidget {
  const RewardChallengeCard({super.key, required this.icon, required this.title, required this.reward, required this.progress});

  final IconData icon;
  final String title;
  final String reward;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0, 1),
                    minHeight: 8,
                    color: AppColors.accent,
                    backgroundColor: AppColors.accent.withValues(alpha: 0.14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(reward, style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

IconData iconForTransaction(WalletTransaction transaction) {
  switch (transaction.type) {
    case TransactionType.topup:
      return Icons.add_card_rounded;
    case TransactionType.transferIn:
      return Icons.call_received_rounded;
    case TransactionType.transferOut:
      return Icons.call_made_rounded;
    case TransactionType.billPayment:
      return Icons.receipt_long_rounded;
  }
}

final DateFormat _transactionDateFormat = DateFormat('d MMM yyyy, h:mm a');

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final color = transaction.isCredit ? AppColors.success : AppColors.danger;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Icon(iconForTransaction(transaction), color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.counterpart, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(
                  _transactionDateFormat.format(transaction.createdAt),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Text(
            '${transaction.isCredit ? '+' : '-'} NPR ${NumberFormat('#,##0').format(transaction.amountNpr)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
