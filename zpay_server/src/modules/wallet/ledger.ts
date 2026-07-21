import crypto from 'node:crypto';
import type { Prisma } from '@prisma/client';
import { prisma } from '../../lib/prisma';
import { ApiError } from '../../utils/ApiError';
import type { TransactionType } from './transaction-types';

type Tx = Prisma.TransactionClient;

export function generateReference(): string {
  const stamp = Date.now().toString(36).toUpperCase();
  const random = crypto.randomBytes(3).toString('hex').toUpperCase();
  return `ZP${stamp}${random}`;
}

export async function getWalletOrThrow(userId: string) {
  const wallet = await prisma.wallet.findUnique({ where: { userId } });
  if (!wallet) {
    throw ApiError.notFound('Wallet not found');
  }
  return wallet;
}

/** Credits a wallet and records the transaction atomically within the given transaction client. */
export async function creditWallet(
  tx: Tx,
  walletId: string,
  amountNpr: number,
  type: TransactionType,
  counterpart: string,
  note?: string,
) {
  await tx.wallet.update({ where: { id: walletId }, data: { balanceNpr: { increment: amountNpr } } });
  return tx.transaction.create({
    data: { walletId, type, amountNpr, counterpart, note, reference: generateReference() },
  });
}

/**
 * Debits a wallet only if it has sufficient balance, using a conditional update so
 * concurrent requests can never push the balance negative.
 */
export async function debitWalletIfSufficient(
  tx: Tx,
  walletId: string,
  amountNpr: number,
  type: TransactionType,
  counterpart: string,
  note?: string,
) {
  const result = await tx.wallet.updateMany({
    where: { id: walletId, balanceNpr: { gte: amountNpr } },
    data: { balanceNpr: { decrement: amountNpr } },
  });

  if (result.count === 0) {
    throw ApiError.badRequest('Insufficient wallet balance');
  }

  return tx.transaction.create({
    data: { walletId, type, amountNpr, counterpart, note, reference: generateReference() },
  });
}
