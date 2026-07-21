import { ApiError } from '../src/utils/ApiError';

describe('ApiError factories', () => {
  it('builds a 400 BAD_REQUEST with optional details', () => {
    const err = ApiError.badRequest('Invalid input', { field: ['required'] });
    expect(err).toBeInstanceOf(Error);
    expect(err.statusCode).toBe(400);
    expect(err.code).toBe('BAD_REQUEST');
    expect(err.message).toBe('Invalid input');
    expect(err.details).toEqual({ field: ['required'] });
  });

  it('builds a 401 UNAUTHORIZED with a default message', () => {
    const err = ApiError.unauthorized();
    expect(err.statusCode).toBe(401);
    expect(err.code).toBe('UNAUTHORIZED');
    expect(err.message).toBe('Authentication required');
  });

  it('builds a 403 FORBIDDEN with a default message', () => {
    const err = ApiError.forbidden();
    expect(err.statusCode).toBe(403);
    expect(err.code).toBe('FORBIDDEN');
  });

  it('builds a 404 NOT_FOUND with a default message', () => {
    const err = ApiError.notFound();
    expect(err.statusCode).toBe(404);
    expect(err.code).toBe('NOT_FOUND');
  });

  it('builds a 409 CONFLICT with a required message', () => {
    const err = ApiError.conflict('Already exists');
    expect(err.statusCode).toBe(409);
    expect(err.code).toBe('CONFLICT');
    expect(err.message).toBe('Already exists');
  });

  it('builds a 429 TOO_MANY_REQUESTS with a default message', () => {
    const err = ApiError.tooManyRequests();
    expect(err.statusCode).toBe(429);
    expect(err.code).toBe('TOO_MANY_REQUESTS');
  });
});
