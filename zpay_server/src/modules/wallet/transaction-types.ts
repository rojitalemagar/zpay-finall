// SQLite has no native enum type, so these are stored as plain strings in Prisma; this
// module is the single source of truth for the allowed values on the TS side.
export type TransactionType = 'TOPUP' | 'TRANSFER_IN' | 'TRANSFER_OUT' | 'BILL_PAYMENT';
export type TransactionStatus = 'COMPLETED' | 'FAILED';
