import { z } from 'zod';
import type { NextFunction, Request, Response } from 'express';
import { validate } from '../src/middleware/validate';

function run(schemas: Parameters<typeof validate>[0], req: Partial<Request>) {
  const next = jest.fn() as NextFunction;
  validate(schemas)(req as Request, {} as Response, next);
  return next as jest.Mock;
}

describe('validate middleware', () => {
  it('replaces req.body with the parsed value on success', () => {
    const schema = z.object({ amount: z.coerce.number() });
    const req: Partial<Request> = { body: { amount: '10' } };

    const next = run({ body: schema }, req);

    expect(next).toHaveBeenCalledWith();
    expect(req.body).toEqual({ amount: 10 });
  });

  it('passes a BAD_REQUEST ApiError to next() on an invalid body', () => {
    const schema = z.object({ amount: z.number() });
    const req: Partial<Request> = { body: { amount: 'not-a-number' } };

    const next = run({ body: schema }, req);

    const err = next.mock.calls[0][0];
    expect(err.statusCode).toBe(400);
    expect(err.code).toBe('BAD_REQUEST');
  });

  it('validates query parameters independently of body', () => {
    const schema = z.object({ limit: z.coerce.number().min(1) });
    const req: Partial<Request> = { query: { limit: '5' } };

    const next = run({ query: schema }, req);

    expect(next).toHaveBeenCalledWith();
    expect(req.query).toEqual({ limit: 5 });
  });

  it('rejects invalid route params', () => {
    const schema = z.object({ id: z.string().min(1) });
    const req: Partial<Request> = { params: { id: '' } };

    const next = run({ params: schema }, req);

    const err = next.mock.calls[0][0];
    expect(err.statusCode).toBe(400);
    expect(err.message).toBe('Invalid route parameters');
  });

  it('calls next() with no error when no schemas are given', () => {
    const req: Partial<Request> = { body: { anything: true } };
    const next = run({}, req);

    expect(next).toHaveBeenCalledWith();
  });
});
