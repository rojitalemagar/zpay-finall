import type { NextFunction, Request, Response } from 'express';
import { requireAuth } from '../src/middleware/auth';
import { signAccessToken } from '../src/utils/jwt';
import { ApiError } from '../src/utils/ApiError';

function mockRequest(header?: string): Request {
  return { headers: { authorization: header } } as unknown as Request;
}

describe('requireAuth', () => {
  it('rejects a request with no Authorization header', () => {
    const next = jest.fn() as NextFunction;
    requireAuth(mockRequest(undefined), {} as Response, next);

    expect(next).toHaveBeenCalledWith(expect.any(ApiError));
    expect((next as jest.Mock).mock.calls[0][0].statusCode).toBe(401);
  });

  it('rejects a header that is not a Bearer token', () => {
    const next = jest.fn() as NextFunction;
    requireAuth(mockRequest('Basic abc123'), {} as Response, next);

    expect((next as jest.Mock).mock.calls[0][0].statusCode).toBe(401);
  });

  it('rejects an invalid Bearer token', () => {
    const next = jest.fn() as NextFunction;
    requireAuth(mockRequest('Bearer not-a-real-token'), {} as Response, next);

    const err = (next as jest.Mock).mock.calls[0][0];
    expect(err.statusCode).toBe(401);
    expect(err.message).toBe('Session expired, please sign in again');
  });

  it('sets req.userId and calls next() with no error for a valid token', () => {
    const token = signAccessToken('user-123');
    const req = mockRequest(`Bearer ${token}`);
    const next = jest.fn() as NextFunction;

    requireAuth(req, {} as Response, next);

    expect(req.userId).toBe('user-123');
    expect(next).toHaveBeenCalledWith();
  });
});
