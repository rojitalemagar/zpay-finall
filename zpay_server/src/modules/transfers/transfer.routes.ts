import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import { sensitiveActionRateLimiter } from '../../middleware/rateLimiter';
import { sendMoneySchema } from './transfer.schemas';
import { sendMoneyHandler } from './transfer.controller';

export const transferRouter = Router();

transferRouter.use(requireAuth);
transferRouter.post('/', sensitiveActionRateLimiter, validate({ body: sendMoneySchema }), sendMoneyHandler);
