import request from 'supertest';
import { app } from './helpers';

describe('request id propagation', () => {
  it('echoes a client-supplied X-Request-Id back on the response', async () => {
    const res = await request(app).get('/health').set('X-Request-Id', 'test-request-id-123');
    expect(res.headers['x-request-id']).toBe('test-request-id-123');
  });

  it('generates a request id when the client sends none', async () => {
    const res = await request(app).get('/health');
    expect(res.headers['x-request-id']).toEqual(expect.any(String));
    expect(res.headers['x-request-id'].length).toBeGreaterThan(0);
  });

  it('includes the request id on an error response', async () => {
    const res = await request(app).get('/api/v1/does-not-exist').set('X-Request-Id', 'trace-me');
    expect(res.status).toBe(404);
    expect(res.body.requestId).toBe('trace-me');
  });
});
