import crypto from 'node:crypto';
import type { Biller } from '@prisma/client';
import { prisma } from '../../lib/prisma';
import { ApiError } from '../../utils/ApiError';
import { verifyUserPin } from '../auth/auth.service';
import { debitWalletIfSufficient, getWalletOrThrow } from '../wallet/ledger';
import { toTransactionDto, type TransactionDto } from '../wallet/wallet.dto';
import type { LookupBillInput, PayBillInput } from './bill.schemas';

export interface BillerDto {
  id: string;
  name: string;
  category: string;
  icon: string;
}

export function toBillerDto(biller: Biller): BillerDto {
  return { id: biller.id, name: biller.name, category: biller.category, icon: biller.icon };
}

export async function listBillers(): Promise<BillerDto[]> {
  const billers = await prisma.biller.findMany({ orderBy: { name: 'asc' } });
  return billers.map(toBillerDto);
}

/**
 * There's no real utility-provider integration in this project, so the "due amount" is
 * derived deterministically from the biller + customer ID: the same account always shows
 * the same bill instead of a random one on every lookup.
 */
export interface BillDueDto {
  biller: BillerDto;
  customerId: string;
  dueAmountNpr: number;
  dueDate: string;
}

export async function lookupDue(input: LookupBillInput): Promise<BillDueDto> {
  const biller = await prisma.biller.findUnique({ where: { id: input.billerId } });
  if (!biller) {
    throw ApiError.notFound('Biller not found');
  }

  const hash = crypto.createHash('sha256').update(`${biller.id}:${input.customerId}`).digest();
  const amountSeed = hash.readUInt32BE(0);
  const daySeed = hash.readUInt32BE(4);

  const dueAmountNpr = 200 + (amountSeed % 2801); // NPR 200 - 3000
  const dueInDays = 3 + (daySeed % 18); // due within 3-20 days
  const dueDate = new Date();
  dueDate.setDate(dueDate.getDate() + dueInDays);

  return {
    biller: toBillerDto(biller),
    customerId: input.customerId,
    dueAmountNpr,
    dueDate: dueDate.toISOString(),
  };
}

export async function payBill(userId: string, input: PayBillInput): Promise<TransactionDto> {
  await verifyUserPin(userId, input.pin);

  const biller = await prisma.biller.findUnique({ where: { id: input.billerId } });
  if (!biller) {
    throw ApiError.notFound('Biller not found');
  }

  const wallet = await getWalletOrThrow(userId);

  const transaction = await prisma.$transaction((tx) =>
    debitWalletIfSufficient(tx, wallet.id, input.amountNpr, 'BILL_PAYMENT', biller.name, input.customerId),
  );

  return toTransactionDto(transaction);
}
