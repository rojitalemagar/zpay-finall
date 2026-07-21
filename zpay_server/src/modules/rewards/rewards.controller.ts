import type { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { ApiError } from '../../utils/ApiError';
import { getRewardsSummary } from './rewards.service';

export const getRewardsHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const summary = await getRewardsSummary(req.userId);
  res.status(200).json(summary);
});
