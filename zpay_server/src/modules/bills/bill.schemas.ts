import { z } from 'zod';

export const lookupBillSchema = z.object({
  billerId: z.string().min(1, 'Select a biller'),
  customerId: z.string().trim().min(2, 'Enter your customer / account ID').max(40),
});
export type LookupBillInput = z.infer<typeof lookupBillSchema>;

export const payBillSchema = z.object({
  billerId: z.string().min(1, 'Select a biller'),
  customerId: z.string().trim().min(2).max(40),
  amountNpr: z.coerce.number().int().min(1).max(500_000),
  pin: z.string().regex(/^\d{4}$/, 'PIN must be exactly 4 digits'),
});
export type PayBillInput = z.infer<typeof payBillSchema>;
