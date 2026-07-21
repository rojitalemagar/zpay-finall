import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import { sensitiveActionRateLimiter } from '../../middleware/rateLimiter';
import { topupSchema, transactionsQuerySchema } from './wallet.schemas';
import { getSummaryHandler, listTransactionsHandler, topupHandler } from './wallet.controller';

export const walletRouter = Router();

walletRouter.use(requireAuth);
walletRouter.get('/', getSummaryHandler);
walletRouter.get('/transactions', validate({ query: transactionsQuerySchema }), listTransactionsHandler);
walletRouter.post('/topup', sensitiveActionRateLimiter, validate({ body: topupSchema }), topupHandler);
