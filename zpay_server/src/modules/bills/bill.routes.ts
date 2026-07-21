import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import { sensitiveActionRateLimiter } from '../../middleware/rateLimiter';
import { lookupBillSchema, payBillSchema } from './bill.schemas';
import { listBillersHandler, lookupBillHandler, payBillHandler } from './bill.controller';

export const billRouter = Router();

billRouter.use(requireAuth);
billRouter.get('/', listBillersHandler);
billRouter.post('/lookup', validate({ body: lookupBillSchema }), lookupBillHandler);
billRouter.post('/pay', sensitiveActionRateLimiter, validate({ body: payBillSchema }), payBillHandler);
