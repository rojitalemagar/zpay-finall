import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import { sensitiveActionRateLimiter } from '../../middleware/rateLimiter';
import { topupSchema, transactionIdParamsSchema, transactionsQuerySchema } from './wallet.schemas';
import { getSummaryHandler, getTransactionHandler, listTransactionsHandler, topupHandler } from './wallet.controller';

export const walletRouter = Router();

walletRouter.use(requireAuth);
walletRouter.get('/', getSummaryHandler);
walletRouter.get('/transactions', validate({ query: transactionsQuerySchema }), listTransactionsHandler);
walletRouter.get(
  '/transactions/:id',
  validate({ params: transactionIdParamsSchema }),
  getTransactionHandler,
);
walletRouter.post('/topup', sensitiveActionRateLimiter, validate({ body: topupSchema }), topupHandler);
