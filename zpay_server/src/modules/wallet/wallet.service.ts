import { prisma } from '../../lib/prisma';
import { ApiError } from '../../utils/ApiError';
import { verifyUserPin } from '../auth/auth.service';
import { creditWallet, getWalletOrThrow } from './ledger';
import { toTransactionDto, type TransactionDto } from './wallet.dto';
import type { TopupInput, TransactionsQuery } from './wallet.schemas';

export interface WalletSummary {
  balanceNpr: number;
  spendingThisMonthNpr: number;
}

export async function getSummary(userId: string): Promise<WalletSummary> {
  const wallet = await getWalletOrThrow(userId);

  const startOfMonth = new Date();
  startOfMonth.setDate(1);
  startOfMonth.setHours(0, 0, 0, 0);

  const spendingAgg = await prisma.transaction.aggregate({
    where: {
      walletId: wallet.id,
      type: { in: ['TRANSFER_OUT', 'BILL_PAYMENT'] },
      createdAt: { gte: startOfMonth },
    },
    _sum: { amountNpr: true },
  });

  return {
    balanceNpr: wallet.balanceNpr,
    spendingThisMonthNpr: spendingAgg._sum.amountNpr ?? 0,
  };
}

export interface TransactionPage {
  items: TransactionDto[];
  nextCursor: string | null;
}

export async function listTransactions(userId: string, query: TransactionsQuery): Promise<TransactionPage> {
  const wallet = await getWalletOrThrow(userId);

  const rows = await prisma.transaction.findMany({
    where: {
      walletId: wallet.id,
      ...(query.type ? { type: query.type } : {}),
      ...(query.search
        ? {
            OR: [
              { counterpart: { contains: query.search } },
              { note: { contains: query.search } },
            ],
          }
        : {}),
    },
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
    take: query.limit + 1,
    ...(query.cursor ? { cursor: { id: query.cursor }, skip: 1 } : {}),
  });

  const hasMore = rows.length > query.limit;
  const items = hasMore ? rows.slice(0, query.limit) : rows;

  return {
    items: items.map(toTransactionDto),
    nextCursor: hasMore ? items[items.length - 1]!.id : null,
  };
}

export async function getTransactionById(userId: string, id: string): Promise<TransactionDto> {
  const wallet = await getWalletOrThrow(userId);

  const transaction = await prisma.transaction.findFirst({ where: { id, walletId: wallet.id } });
  if (!transaction) {
    throw ApiError.notFound('Transaction not found');
  }

  return toTransactionDto(transaction);
}

export async function topup(userId: string, input: TopupInput): Promise<TransactionDto> {
  await verifyUserPin(userId, input.pin);
  const wallet = await getWalletOrThrow(userId);

  const transaction = await prisma.$transaction((tx) =>
    creditWallet(tx, wallet.id, input.amountNpr, 'TOPUP', input.source),
  );

  return toTransactionDto(transaction);
}
