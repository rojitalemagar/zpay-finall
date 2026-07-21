import type { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { ApiError } from '../../utils/ApiError';
import * as transferService from './transfer.service';

export const sendMoneyHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const transaction = await transferService.sendMoney(req.userId, req.body);
  res.status(201).json({ transaction });
});
