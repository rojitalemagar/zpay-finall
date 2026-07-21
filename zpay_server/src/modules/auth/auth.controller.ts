import type { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { ApiError } from '../../utils/ApiError';
import * as authService from './auth.service';

export const registerHandler = asyncHandler(async (req: Request, res: Response) => {
  const result = await authService.register(req.body, req.ip);
  res.status(201).json(result);
});

export const loginHandler = asyncHandler(async (req: Request, res: Response) => {
  const result = await authService.login(req.body, req.ip);
  res.status(200).json(result);
});

export const refreshHandler = asyncHandler(async (req: Request, res: Response) => {
  const result = await authService.refresh(req.body.refreshToken);
  res.status(200).json(result);
});

export const logoutHandler = asyncHandler(async (req: Request, res: Response) => {
  await authService.logout(req.body.refreshToken);
  res.status(204).send();
});

export const setPinHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  await authService.setPin(req.userId, req.body.pin);
  res.status(204).send();
});

export const sendOtpHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const code = await authService.sendOtp(req.userId);
  // No SMS provider is wired up in this project (see README) -- outside of production the
  // code is echoed back so the verification flow can actually be exercised end-to-end.
  const devCode = process.env.NODE_ENV !== 'production' ? code : undefined;
  res.status(202).json({ message: 'A verification code was generated', devCode });
});

export const verifyOtpHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  await authService.verifyOtp(req.userId, req.body.code);
  res.status(200).json({ message: 'Phone number verified' });
});
