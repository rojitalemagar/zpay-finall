import request from 'supertest';
import { app, registerVerifiedUserWithPin } from './helpers';

describe('rewards', () => {
  it('computes points and achievements from real transactions', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();

    const initial = await request(app).get('/api/v1/rewards').set('Authorization', `Bearer ${accessToken}`);
    expect(initial.status).toBe(200);
    expect(initial.body.points).toBe(0);
    expect(initial.body.achievements.find((a: { id: string }) => a.id === 'first-transaction').unlocked).toBe(false);

    await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ amountNpr: 5000, source: 'Bank Account', pin: '1234' });

    const afterTopup = await request(app).get('/api/v1/rewards').set('Authorization', `Bearer ${accessToken}`);
    expect(afterTopup.body.achievements.find((a: { id: string }) => a.id === 'first-transaction').unlocked).toBe(true);
    expect(afterTopup.body.achievements.find((a: { id: string }) => a.id === 'saving-milestone').unlocked).toBe(true);
    expect(afterTopup.body.challenges.find((c: { id: string }) => c.id === 'add-money').progress).toBe(1);
  });
});
