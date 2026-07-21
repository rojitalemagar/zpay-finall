import { z } from 'zod';

export const lookupQuerySchema = z.object({
  phone: z.string().regex(/^9[678]\d{8}$/, 'Enter a valid 10-digit Nepali phone number'),
});

export const updateMeSchema = z.object({
  fullName: z.string().trim().min(2).max(80).optional(),
});
