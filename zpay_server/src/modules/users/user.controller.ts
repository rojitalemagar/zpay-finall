import type { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { ApiError } from '../../utils/ApiError';
import * as userService from './user.service';

export const lookupHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const phone = req.query.phone as string;
  const recipient = await userService.lookupByPhone(phone, req.userId);
  res.status(200).json(recipient);
});

export const getMeHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const user = await userService.getMe(req.userId);
  res.status(200).json({ user });
});

export const updateMeHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const user = await userService.updateMe(req.userId, req.body);
  res.status(200).json({ user });
});
