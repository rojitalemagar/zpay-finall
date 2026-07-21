import { Prisma } from '@prisma/client';
import type { Request, Response } from 'express';
import { errorHandler, notFoundHandler } from '../src/middleware/errorHandler';
import { ApiError } from '../src/utils/ApiError';

function mockResponse() {
  const res = {} as Response;
  res.status = jest.fn().mockReturnValue(res);
  res.json = jest.fn().mockReturnValue(res);
  return res;
}

describe('notFoundHandler', () => {
  it('returns a 404 with the requested method and path', () => {
    const req = { method: 'GET', originalUrl: '/api/v1/nope' } as Request;
    const res = mockResponse();

    notFoundHandler(req, res);

    expect(res.status).toHaveBeenCalledWith(404);
    expect(res.json).toHaveBeenCalledWith({
      error: { code: 'NOT_FOUND', message: 'Route GET /api/v1/nope not found' },
    });
  });
});

describe('errorHandler', () => {
  it('serializes an ApiError using its own status, code, and details', () => {
    const res = mockResponse();
    const err = ApiError.badRequest('Bad input', { field: ['required'] });

    errorHandler(err, {} as Request, res, jest.fn());

    expect(res.status).toHaveBeenCalledWith(400);
    expect(res.json).toHaveBeenCalledWith({
      error: { code: 'BAD_REQUEST', message: 'Bad input', details: { field: ['required'] } },
    });
  });

  it('maps a Prisma unique-constraint error to a 409 conflict', () => {
    const res = mockResponse();
    const err = new Prisma.PrismaClientKnownRequestError('Unique constraint failed', {
      code: 'P2002',
      clientVersion: '5.22.0',
    });

    errorHandler(err, {} as Request, res, jest.fn());

    expect(res.status).toHaveBeenCalledWith(409);
    expect(res.json).toHaveBeenCalledWith({
      error: { code: 'CONFLICT', message: 'A record with these details already exists' },
    });
  });

  it('falls back to a generic 500 for an unrecognized error', () => {
    const res = mockResponse();

    errorHandler(new Error('boom'), {} as Request, res, jest.fn());

    expect(res.status).toHaveBeenCalledWith(500);
    expect(res.json).toHaveBeenCalledWith({
      error: { code: 'INTERNAL_ERROR', message: 'Something went wrong. Please try again.' },
    });
  });
});
