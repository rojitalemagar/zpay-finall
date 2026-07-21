import request from 'supertest';
import { app, registerVerifiedUserWithPin } from './helpers';

async function topUp(accessToken: string, amountNpr: number) {
  await request(app)
    .post('/api/v1/wallet/topup')
    .set('Authorization', `Bearer ${accessToken}`)
    .send({ amountNpr, source: 'Bank Account', pin: '1234' });
}

describe('transfers', () => {
  it('looks up a recipient by phone and rejects an unknown number', async () => {
    const sender = await registerVerifiedUserWithPin();
    const recipient = await registerVerifiedUserWithPin();

    const found = await request(app)
      .get(`/api/v1/users/lookup?phone=${recipient.identity.phone}`)
      .set('Authorization', `Bearer ${sender.accessToken}`);
    expect(found.status).toBe(200);
    expect(found.body.fullName).toBe(recipient.identity.fullName);

    const notFound = await request(app)
      .get('/api/v1/users/lookup?phone=9899999999')
      .set('Authorization', `Bearer ${sender.accessToken}`);
    expect(notFound.status).toBe(404);
  });

  it('moves money atomically between two wallets', async () => {
    const sender = await registerVerifiedUserWithPin();
    const recipient = await registerVerifiedUserWithPin();
    await topUp(sender.accessToken, 2000);

    const transfer = await request(app)
      .post('/api/v1/transfers')
      .set('Authorization', `Bearer ${sender.accessToken}`)
      .send({ recipientPhone: recipient.identity.phone, amountNpr: 500, note: 'Lunch', pin: '1234' });

    expect(transfer.status).toBe(201);
    expect(transfer.body.transaction.type).toBe('TRANSFER_OUT');
    expect(transfer.body.transaction.amountNpr).toBe(500);

    const senderBalance = await request(app).get('/api/v1/wallet').set('Authorization', `Bearer ${sender.accessToken}`);
    expect(senderBalance.body.balanceNpr).toBe(1500);

    const recipientBalance = await request(app)
      .get('/api/v1/wallet')
      .set('Authorization', `Bearer ${recipient.accessToken}`);
    expect(recipientBalance.body.balanceNpr).toBe(500);
  });

  it('rejects a transfer that exceeds the sender balance', async () => {
    const sender = await registerVerifiedUserWithPin();
    const recipient = await registerVerifiedUserWithPin();
    await topUp(sender.accessToken, 100);

    const res = await request(app)
      .post('/api/v1/transfers')
      .set('Authorization', `Bearer ${sender.accessToken}`)
      .send({ recipientPhone: recipient.identity.phone, amountNpr: 5000, pin: '1234' });

    expect(res.status).toBe(400);

    const senderBalance = await request(app).get('/api/v1/wallet').set('Authorization', `Bearer ${sender.accessToken}`);
    expect(senderBalance.body.balanceNpr).toBe(100);
  });

  it('rejects sending money to an unregistered phone number', async () => {
    const sender = await registerVerifiedUserWithPin();
    await topUp(sender.accessToken, 1000);

    const res = await request(app)
      .post('/api/v1/transfers')
      .set('Authorization', `Bearer ${sender.accessToken}`)
      .send({ recipientPhone: '9899999999', amountNpr: 100, pin: '1234' });

    expect(res.status).toBe(404);
  });

  it('rejects sending money to yourself', async () => {
    const sender = await registerVerifiedUserWithPin();
    await topUp(sender.accessToken, 1000);

    const res = await request(app)
      .post('/api/v1/transfers')
      .set('Authorization', `Bearer ${sender.accessToken}`)
      .send({ recipientPhone: sender.identity.phone, amountNpr: 100, pin: '1234' });

    expect(res.status).toBe(400);
  });
});
