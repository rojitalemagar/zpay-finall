import { z } from 'zod';

export const TOPUP_SOURCES = ['Bank Account', 'Debit / Credit Card', 'ConnectIPS'] as const;

export const topupSchema = z.object({
  amountNpr: z.coerce.number().int().min(10, 'Minimum top-up is NPR 10').max(500_000),
  source: z.enum(TOPUP_SOURCES),
  pin: z.string().regex(/^\d{4}$/, 'PIN must be exactly 4 digits'),
});
export type TopupInput = z.infer<typeof topupSchema>;

export const transactionsQuerySchema = z.object({
  cursor: z.string().optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
  type: z.enum(['TOPUP', 'TRANSFER_IN', 'TRANSFER_OUT', 'BILL_PAYMENT']).optional(),
  search: z.string().trim().max(80).optional(),
});
export type TransactionsQuery = z.infer<typeof transactionsQuerySchema>;

export const transactionIdParamsSchema = z.object({
  id: z.string().min(1),
});
export type TransactionIdParams = z.infer<typeof transactionIdParamsSchema>;
