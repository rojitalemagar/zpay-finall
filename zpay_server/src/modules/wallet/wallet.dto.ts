import type { Transaction } from '@prisma/client';
import type { TransactionStatus, TransactionType } from './transaction-types';

export interface TransactionDto {
  id: string;
  type: TransactionType;
  amountNpr: number;
  counterpart: string;
  reference: string;
  status: TransactionStatus;
  note: string | null;
  createdAt: string;
}

export function toTransactionDto(tx: Transaction): TransactionDto {
  return {
    id: tx.id,
    type: tx.type as TransactionType,
    amountNpr: tx.amountNpr,
    counterpart: tx.counterpart,
    reference: tx.reference,
    status: tx.status as TransactionStatus,
    note: tx.note,
    createdAt: tx.createdAt.toISOString(),
  };
}
