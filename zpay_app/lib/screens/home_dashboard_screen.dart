import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../routes.dart';
import '../state/auth_provider.dart';
import '../state/wallet_provider.dart';
import '../theme.dart';
import '../widgets/app_message.dart';
import '../widgets/async_state.dart';
import '../widgets/cards.dart';
import '../widgets/layout.dart';
import '../widgets/tiles.dart';
import 'scan_qr_screen.dart';

final NumberFormat _npr = NumberFormat('#,##0');

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<WalletProvider>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final wallet = context.watch<WalletProvider>();

    return ZPayScrollPage(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
      onRefresh: wallet.refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary,
                child: Text(
                  (user?.fullName.isNotEmpty ?? false) ? user!.fullName[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi, ${user?.fullName.split(' ').first ?? ''}',
                      style: const TextStyle(color: AppColors.ink, fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    const Text('Ready to manage your money', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Notifications',
                onPressed: () => showAppMessage(context, 'No new notifications'),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (wallet.isLoading && wallet.summary == null)
            const LoadingView()
          else if (wallet.error != null && wallet.summary == null)
            InlineErrorView(message: wallet.error!, onRetry: wallet.refresh)
          else ...[
            _WalletBalanceCard(balanceNpr: wallet.summary?.balanceNpr ?? 0),
            const SizedBox(height: 18),
            const SectionTitle('Quick Actions'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.05,
              children: [
                ActionTile(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan QR',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanQrScreen())),
                ),
                ActionTile(
                  icon: Icons.send_rounded,
                  label: 'Send',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.sendMoney),
                ),
                ActionTile(
                  icon: Icons.receipt_long_rounded,
                  label: 'Bills',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.bills),
                ),
                ActionTile(
                  icon: Icons.phone_iphone_rounded,
                  label: 'Top Up',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.addMoney),
                ),
                ActionTile(
                  icon: Icons.account_balance_rounded,
                  label: 'Bank',
                  onTap: () => showAppMessage(context, 'Bank linking is out of scope for this demo build'),
                ),
                ActionTile(
                  icon: Icons.local_offer_rounded,
                  label: 'Offers',
                  onTap: () => showAppMessage(context, 'No active offers right now'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionTitle('This Month'),
            const SizedBox(height: 10),
            AmountSummary(
              title: 'Spending this month',
              amount: 'NPR ${_npr.format(wallet.summary?.spendingThisMonthNpr ?? 0)}',
              icon: Icons.insights_rounded,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: SectionTitle('Recent Transactions')),
                TextButton(onPressed: () => showAppMessage(context, 'Open the History tab to see everything'), child: const Text('View All')),
              ],
            ),
            const SizedBox(height: 4),
            if (wallet.recentTransactions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No transactions yet', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < wallet.recentTransactions.length; i++) ...[
                    TransactionTile(transaction: wallet.recentTransactions[i]),
                    if (i != wallet.recentTransactions.length - 1) const SizedBox(height: 10),
                  ],
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _WalletBalanceCard extends StatelessWidget {
  const _WalletBalanceCard({required this.balanceNpr});

  final int balanceNpr;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primaryDark, AppColors.primary], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Wallet Balance', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('NPR ${_npr.format(balanceNpr)}', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.addMoney),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Money'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.sendMoney),
                  icon: const Icon(Icons.north_east_rounded),
                  label: const Text('Send'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
