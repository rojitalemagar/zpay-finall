import request from 'supertest';
import { app, registerUser } from './helpers';

describe('auth-service edge cases', () => {
  it('rejects a money-movement action for a user with no PIN set', async () => {
    const { body } = await registerUser();
    const accessToken = body.tokens.accessToken;

    const res = await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ amountNpr: 100, source: 'Bank Account', pin: '1234' });

    expect(res.status).toBe(400);
    expect(res.body.error.message).toBe('Set up your ZPay PIN first');
  });

  it('does not re-issue an OTP once the phone number is already verified', async () => {
    const { body } = await registerUser();
    const accessToken = body.tokens.accessToken;

    const firstSend = await request(app).post('/api/v1/auth/otp/send').set('Authorization', `Bearer ${accessToken}`);
    await request(app)
      .post('/api/v1/auth/otp/verify')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ code: firstSend.body.devCode });

    const secondSend = await request(app).post('/api/v1/auth/otp/send').set('Authorization', `Bearer ${accessToken}`);
    expect(secondSend.status).toBe(202);
    expect(secondSend.body.devCode).toBeNull();
  });
});
