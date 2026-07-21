import request from 'supertest';
import packageJson from '../package.json';
import { app } from './helpers';

describe('GET /api/v1/version', () => {
  it('returns the API name and version from package.json', async () => {
    const res = await request(app).get('/api/v1/version');

    expect(res.status).toBe(200);
    expect(res.body).toEqual({ name: packageJson.name, version: packageJson.version });
  });

  it('requires no authentication', async () => {
    const res = await request(app).get('/api/v1/version');
    expect(res.status).not.toBe(401);
  });
});
