import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { getRewardsHandler } from './rewards.controller';

export const rewardsRouter = Router();

rewardsRouter.use(requireAuth);
rewardsRouter.get('/', getRewardsHandler);
