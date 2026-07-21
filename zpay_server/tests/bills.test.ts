import request from 'supertest';
import { app, registerVerifiedUserWithPin } from './helpers';

describe('bills', () => {
  it('lists the seeded billers', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();
    const res = await request(app).get('/api/v1/bills').set('Authorization', `Bearer ${accessToken}`);

    expect(res.status).toBe(200);
    expect(res.body.billers.length).toBeGreaterThan(0);
    expect(res.body.billers.map((b: { name: string }) => b.name)).toContain('Electricity');
  });

  it('returns a deterministic due amount for the same customer ID', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();
    const billers = await request(app).get('/api/v1/bills').set('Authorization', `Bearer ${accessToken}`);
    const electricity = billers.body.billers.find((b: { name: string }) => b.name === 'Electricity');

    const first = await request(app)
      .post('/api/v1/bills/lookup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ billerId: electricity.id, customerId: 'NEA-20486' });
    const second = await request(app)
      .post('/api/v1/bills/lookup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ billerId: electricity.id, customerId: 'NEA-20486' });

    expect(first.status).toBe(200);
    expect(first.body.dueAmountNpr).toBe(second.body.dueAmountNpr);
  });

  it('pays a bill and rejects payment on insufficient balance', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();
    const billers = await request(app).get('/api/v1/bills').set('Authorization', `Bearer ${accessToken}`);
    const electricity = billers.body.billers.find((b: { name: string }) => b.name === 'Electricity');

    const shortOnFunds = await request(app)
      .post('/api/v1/bills/pay')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ billerId: electricity.id, customerId: 'NEA-20486', amountNpr: 1250, pin: '1234' });
    expect(shortOnFunds.status).toBe(400);

    await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ amountNpr: 2000, source: 'Bank Account', pin: '1234' });

    const paid = await request(app)
      .post('/api/v1/bills/pay')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ billerId: electricity.id, customerId: 'NEA-20486', amountNpr: 1250, pin: '1234' });

    expect(paid.status).toBe(201);
    expect(paid.body.transaction.type).toBe('BILL_PAYMENT');
    expect(paid.body.transaction.counterpart).toBe('Electricity');
  });
});
