import request from 'supertest';
import { app, registerVerifiedUserWithPin } from './helpers';

describe('wallet', () => {
  it('starts with a zero balance', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();
    const res = await request(app).get('/api/v1/wallet').set('Authorization', `Bearer ${accessToken}`);

    expect(res.status).toBe(200);
    expect(res.body.balanceNpr).toBe(0);
  });

  it('tops up the wallet with a correct PIN and rejects a wrong PIN', async () => {
    const { accessToken } = await registerVerifiedUserWithPin('1234');

    const wrongPin = await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ amountNpr: 1000, source: 'Bank Account', pin: '9999' });
    expect(wrongPin.status).toBe(403);

    const topup = await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ amountNpr: 1000, source: 'Bank Account', pin: '1234' });
    expect(topup.status).toBe(201);
    expect(topup.body.transaction.type).toBe('TOPUP');
    expect(topup.body.transaction.amountNpr).toBe(1000);

    const balance = await request(app).get('/api/v1/wallet').set('Authorization', `Bearer ${accessToken}`);
    expect(balance.body.balanceNpr).toBe(1000);
  });

  it('rejects a top-up above the allowed maximum', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();
    const res = await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ amountNpr: 999_999_999, source: 'Bank Account', pin: '1234' });
    expect(res.status).toBe(400);
  });

  it('lists transactions with type filtering and pagination', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();

    for (let i = 0; i < 3; i += 1) {
      await request(app)
        .post('/api/v1/wallet/topup')
        .set('Authorization', `Bearer ${accessToken}`)
        .send({ amountNpr: 100 + i, source: 'ConnectIPS', pin: '1234' });
    }

    const page1 = await request(app)
      .get('/api/v1/wallet/transactions?limit=2&type=TOPUP')
      .set('Authorization', `Bearer ${accessToken}`);

    expect(page1.status).toBe(200);
    expect(page1.body.items).toHaveLength(2);
    expect(page1.body.nextCursor).toEqual(expect.any(String));

    const page2 = await request(app)
      .get(`/api/v1/wallet/transactions?limit=2&type=TOPUP&cursor=${page1.body.nextCursor}`)
      .set('Authorization', `Bearer ${accessToken}`);

    expect(page2.status).toBe(200);
    expect(page2.body.items).toHaveLength(1);
    expect(page2.body.nextCursor).toBeNull();
  });

  it('fetches a single transaction by id', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();
    const topup = await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ amountNpr: 500, source: 'Bank Account', pin: '1234' });

    const res = await request(app)
      .get(`/api/v1/wallet/transactions/${topup.body.transaction.id}`)
      .set('Authorization', `Bearer ${accessToken}`);

    expect(res.status).toBe(200);
    expect(res.body.transaction.id).toBe(topup.body.transaction.id);
    expect(res.body.transaction.amountNpr).toBe(500);
  });

  it('returns 404 for a transaction that does not exist', async () => {
    const { accessToken } = await registerVerifiedUserWithPin();

    const res = await request(app)
      .get('/api/v1/wallet/transactions/not-a-real-id')
      .set('Authorization', `Bearer ${accessToken}`);

    expect(res.status).toBe(404);
  });

  it("returns 404 for another user's transaction", async () => {
    const { accessToken: ownerToken } = await registerVerifiedUserWithPin();
    const topup = await request(app)
      .post('/api/v1/wallet/topup')
      .set('Authorization', `Bearer ${ownerToken}`)
      .send({ amountNpr: 500, source: 'Bank Account', pin: '1234' });

    const { accessToken: otherToken } = await registerVerifiedUserWithPin();
    const res = await request(app)
      .get(`/api/v1/wallet/transactions/${topup.body.transaction.id}`)
      .set('Authorization', `Bearer ${otherToken}`);

    expect(res.status).toBe(404);
  });
});
