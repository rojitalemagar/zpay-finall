import request from 'supertest';
import { app, registerUser, uniqueIdentity } from './helpers';

describe('auth flow', () => {
  it('registers a new user and returns tokens', async () => {
    const identity = uniqueIdentity();
    const res = await request(app).post('/api/v1/auth/register').send(identity);

    expect(res.status).toBe(201);
    expect(res.body.user.phone).toBe(identity.phone);
    expect(res.body.user.hasPin).toBe(false);
    expect(res.body.tokens.accessToken).toEqual(expect.any(String));
    expect(res.body.tokens.refreshToken).toEqual(expect.any(String));
  });

  it('rejects registration with a duplicate phone number', async () => {
    const identity = uniqueIdentity();
    await request(app).post('/api/v1/auth/register').send(identity);
    const res = await request(app).post('/api/v1/auth/register').send({ ...identity, email: `dup.${Date.now()}@zpay.test` });

    expect(res.status).toBe(409);
  });

  it('rejects registration with an invalid phone number', async () => {
    const identity = uniqueIdentity();
    const res = await request(app)
      .post('/api/v1/auth/register')
      .send({ ...identity, phone: '12345' });

    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('BAD_REQUEST');
  });

  it('logs in with correct credentials and rejects wrong password', async () => {
    const { identity } = await registerUser();

    const good = await request(app)
      .post('/api/v1/auth/login')
      .send({ identifier: identity.phone, password: identity.password });
    expect(good.status).toBe(200);

    const bad = await request(app)
      .post('/api/v1/auth/login')
      .send({ identifier: identity.phone, password: 'wrong-password' });
    expect(bad.status).toBe(401);
  });

  it('rotates refresh tokens and rejects reuse of a revoked one', async () => {
    const { body } = await registerUser();
    const firstRefresh = body.tokens.refreshToken;

    const refreshed = await request(app).post('/api/v1/auth/refresh').send({ refreshToken: firstRefresh });
    expect(refreshed.status).toBe(200);
    expect(refreshed.body.tokens.refreshToken).not.toBe(firstRefresh);

    const reused = await request(app).post('/api/v1/auth/refresh').send({ refreshToken: firstRefresh });
    expect(reused.status).toBe(401);
  });

  it('revokes the refresh token on logout', async () => {
    const { body } = await registerUser();
    const { refreshToken } = body.tokens;

    const logoutRes = await request(app).post('/api/v1/auth/logout').send({ refreshToken });
    expect(logoutRes.status).toBe(204);

    const afterLogout = await request(app).post('/api/v1/auth/refresh').send({ refreshToken });
    expect(afterLogout.status).toBe(401);
  });

  it('requires an access token to set a PIN', async () => {
    const res = await request(app).post('/api/v1/auth/pin').send({ pin: '1234' });
    expect(res.status).toBe(401);
  });

  it('sets a PIN and generates a verifiable OTP code', async () => {
    const { body } = await registerUser();
    const accessToken = body.tokens.accessToken;

    const setPin = await request(app)
      .post('/api/v1/auth/pin')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ pin: '4321' });
    expect(setPin.status).toBe(204);

    const sendOtp = await request(app)
      .post('/api/v1/auth/otp/send')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(sendOtp.status).toBe(202);
    expect(sendOtp.body.devCode).toMatch(/^\d{6}$/);

    const wrongCode = await request(app)
      .post('/api/v1/auth/otp/verify')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ code: '000000' });
    expect(wrongCode.status).toBe(400);

    const rightCode = await request(app)
      .post('/api/v1/auth/otp/verify')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ code: sendOtp.body.devCode });
    expect(rightCode.status).toBe(200);
  });

});
