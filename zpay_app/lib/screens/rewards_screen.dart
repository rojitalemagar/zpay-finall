import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../models/rewards_summary.dart';
import '../services/rewards_service.dart';
import '../theme.dart';
import '../widgets/async_state.dart';
import '../widgets/cards.dart';
import '../widgets/layout.dart';
import '../widgets/tiles.dart';

IconData _iconForChallenge(String id) {
  switch (id) {
    case 'pay-a-bill':
      return Icons.receipt_long_rounded;
    case 'add-money':
      return Icons.savings_rounded;
    default:
      return Icons.flag_rounded;
  }
}

IconData _iconForAchievement(String id) {
  switch (id) {
    case 'first-transaction':
      return Icons.rocket_launch_rounded;
    case 'bill-payer':
      return Icons.workspace_premium_rounded;
    case 'payment-champion':
      return Icons.payments_rounded;
    case 'saving-milestone':
      return Icons.lock_clock_rounded;
    default:
      return Icons.emoji_events_rounded;
  }
}

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  late final RewardsService _rewardsService = context.read<RewardsService>();
  RewardsSummary? _summary;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final summary = await _rewardsService.getSummary();
      if (mounted) setState(() => _summary = summary);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ZPayScrollPage(
      title: 'Rewards',
      onRefresh: _load,
      child: _error != null
          ? InlineErrorView(message: _error!, onRetry: _load)
          : _summary == null
          ? const LoadingView()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.stars_rounded, color: AppColors.accent, size: 34),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_summary!.points} ZPoints',
                              style: const TextStyle(color: AppColors.ink, fontSize: 22, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Earn points from bills and transfers.',
                              style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SectionTitle('Weekly Challenges'),
                const SizedBox(height: 10),
                for (final challenge in _summary!.challenges) ...[
                  RewardChallengeCard(
                    icon: _iconForChallenge(challenge.id),
                    title: challenge.title,
                    reward: challenge.rewardLabel,
                    progress: challenge.progress,
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                const SectionTitle('Achievements'),
                const SizedBox(height: 10),
                for (final achievement in _summary!.achievements) ...[
                  AchievementTile(
                    icon: _iconForAchievement(achievement.id),
                    title: achievement.title,
                    subtitle: achievement.subtitle,
                    unlocked: achievement.unlocked,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }
}
