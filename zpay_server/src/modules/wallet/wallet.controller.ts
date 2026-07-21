import type { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { ApiError } from '../../utils/ApiError';
import * as walletService from './wallet.service';
import type { TransactionIdParams, TransactionsQuery } from './wallet.schemas';

export const getSummaryHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const summary = await walletService.getSummary(req.userId);
  res.status(200).json(summary);
});

export const listTransactionsHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const page = await walletService.listTransactions(req.userId, req.query as unknown as TransactionsQuery);
  res.status(200).json(page);
});

export const getTransactionHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const { id } = req.params as unknown as TransactionIdParams;
  const transaction = await walletService.getTransactionById(req.userId, id);
  res.status(200).json({ transaction });
});

export const topupHandler = asyncHandler(async (req: Request, res: Response) => {
  if (!req.userId) throw ApiError.unauthorized();
  const transaction = await walletService.topup(req.userId, req.body);
  res.status(201).json({ transaction });
});
