import express from 'express';
import request from 'supertest';
import { sensitiveActionRateLimiter } from '../src/middleware/rateLimiter';

function buildLimitedApp() {
  const app = express();
  app.post('/limited', sensitiveActionRateLimiter, (_req, res) => res.status(200).json({ ok: true }));
  return app;
}

describe('sensitiveActionRateLimiter', () => {
  it('allows requests under the limit and blocks the request that exceeds it', async () => {
    const app = buildLimitedApp();

    for (let i = 0; i < 30; i += 1) {
      const res = await request(app).post('/limited');
      expect(res.status).toBe(200);
    }

    const blocked = await request(app).post('/limited');
    expect(blocked.status).toBe(429);
    expect(blocked.body.error.code).toBe('TOO_MANY_REQUESTS');
  });
});
