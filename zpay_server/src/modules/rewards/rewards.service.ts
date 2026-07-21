import { prisma } from '../../lib/prisma';
import { getWalletOrThrow } from '../wallet/ledger';

const POINTS_PER_NPR_SPENT = 1 / 100;

function startOfWeek(): Date {
  const now = new Date();
  const day = now.getDay(); // 0 = Sunday
  const diffToMonday = (day + 6) % 7;
  const monday = new Date(now);
  monday.setDate(now.getDate() - diffToMonday);
  monday.setHours(0, 0, 0, 0);
  return monday;
}

export interface RewardChallengeDto {
  id: string;
  title: string;
  rewardLabel: string;
  progress: number; // 0..1
}

export interface AchievementDto {
  id: string;
  title: string;
  subtitle: string;
  unlocked: boolean;
}

export interface RewardsSummaryDto {
  points: number;
  challenges: RewardChallengeDto[];
  achievements: AchievementDto[];
}

/**
 * All figures here are derived from the user's real transaction history and wallet
 * balance -- there is no separate "points ledger", it's computed on read.
 */
export async function getRewardsSummary(userId: string): Promise<RewardsSummaryDto> {
  const wallet = await getWalletOrThrow(userId);
  const weekStart = startOfWeek();

  const [spendAgg, totalCount, billPaymentCount, transferOutCount, billPaymentsThisWeek, topupsThisWeek] =
    await Promise.all([
      prisma.transaction.aggregate({
        where: { walletId: wallet.id, type: { in: ['TRANSFER_OUT', 'BILL_PAYMENT'] } },
        _sum: { amountNpr: true },
      }),
      prisma.transaction.count({ where: { walletId: wallet.id } }),
      prisma.transaction.count({ where: { walletId: wallet.id, type: 'BILL_PAYMENT' } }),
      prisma.transaction.count({ where: { walletId: wallet.id, type: 'TRANSFER_OUT' } }),
      prisma.transaction.count({
        where: { walletId: wallet.id, type: 'BILL_PAYMENT', createdAt: { gte: weekStart } },
      }),
      prisma.transaction.count({
        where: { walletId: wallet.id, type: 'TOPUP', createdAt: { gte: weekStart } },
      }),
    ]);

  const totalSpend = spendAgg._sum.amountNpr ?? 0;
  const points = Math.floor(totalSpend * POINTS_PER_NPR_SPENT);

  return {
    points,
    challenges: [
      {
        id: 'pay-a-bill',
        title: 'Pay one bill this week',
        rewardLabel: '+80 points',
        progress: Math.min(billPaymentsThisWeek, 1),
      },
      {
        id: 'add-money',
        title: 'Add money to your wallet this week',
        rewardLabel: '+50 points',
        progress: Math.min(topupsThisWeek, 1),
      },
    ],
    achievements: [
      {
        id: 'first-transaction',
        title: 'Getting Started',
        subtitle: 'Completed your first ZPay transaction',
        unlocked: totalCount >= 1,
      },
      {
        id: 'bill-payer',
        title: 'Budget Keeper',
        subtitle: 'Paid a bill through ZPay',
        unlocked: billPaymentCount >= 1,
      },
      {
        id: 'payment-champion',
        title: 'Cashback Champion',
        subtitle: 'Made 5 payments or transfers',
        unlocked: billPaymentCount + transferOutCount >= 5,
      },
      {
        id: 'saving-milestone',
        title: 'Saving Milestone',
        subtitle: 'Kept a balance of NPR 5,000 or more',
        unlocked: wallet.balanceNpr >= 5000,
      },
    ],
  };
}
