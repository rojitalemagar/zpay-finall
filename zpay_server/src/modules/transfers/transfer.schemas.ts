import { z } from 'zod';

export const sendMoneySchema = z.object({
  recipientPhone: z.string().regex(/^9[678]\d{8}$/, 'Enter a valid 10-digit Nepali phone number'),
  amountNpr: z.coerce.number().int().min(10, 'Minimum transfer is NPR 10').max(500_000),
  note: z.string().trim().max(140).optional(),
  pin: z.string().regex(/^\d{4}$/, 'PIN must be exactly 4 digits'),
});
export type SendMoneyInput = z.infer<typeof sendMoneySchema>;
