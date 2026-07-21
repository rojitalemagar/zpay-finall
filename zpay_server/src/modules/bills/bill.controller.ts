import type { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { ApiError } from '../../utils/ApiError';
import * as billService from './bill.service';

export const listBillersHandler = asyncHandler(async (_req: Request, res: Response) => {
  const billers = await billService.listBillers();
  res.status(200).json({ billers });
});

export const lookupBillHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const bill = await billService.lookupDue(req.body);
  res.status(200).json(bill);
});

export const payBillHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const transaction = await billService.payBill(req.userId, req.body);
  res.status(201).json({ transaction });
});
