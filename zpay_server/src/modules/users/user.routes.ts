import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import { lookupQuerySchema, updateMeSchema } from './user.schemas';
import { getMeHandler, lookupHandler, updateMeHandler } from './user.controller';

export const userRouter = Router();

userRouter.use(requireAuth);
userRouter.get('/lookup', validate({ query: lookupQuerySchema }), lookupHandler);
userRouter.get('/me', getMeHandler);
userRouter.patch('/me', validate({ body: updateMeSchema }), updateMeHandler);
