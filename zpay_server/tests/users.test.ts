import request from 'supertest';
import { app, registerUser, uniqueIdentity } from './helpers';

describe('users module', () => {
  it('returns the authenticated user on GET /me', async () => {
    const { identity, body } = await registerUser();

    const res = await request(app).get('/api/v1/users/me').set('Authorization', `Bearer ${body.tokens.accessToken}`);

    expect(res.status).toBe(200);
    expect(res.body.user.phone).toBe(identity.phone);
    expect(res.body.user.email).toBe(identity.email);
    expect(res.body.user.hasPin).toBe(false);
  });

  it('rejects GET /me without a token', async () => {
    const res = await request(app).get('/api/v1/users/me');
    expect(res.status).toBe(401);
  });

  it('updates the full name on PATCH /me', async () => {
    const { body } = await registerUser();
    const accessToken = body.tokens.accessToken;

    const res = await request(app)
      .patch('/api/v1/users/me')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ fullName: 'Updated Name' });

    expect(res.status).toBe(200);
    expect(res.body.user.fullName).toBe('Updated Name');

    const me = await request(app).get('/api/v1/users/me').set('Authorization', `Bearer ${accessToken}`);
    expect(me.body.user.fullName).toBe('Updated Name');
  });

  it('rejects a too-short full name on PATCH /me', async () => {
    const { body } = await registerUser();

    const res = await request(app)
      .patch('/api/v1/users/me')
      .set('Authorization', `Bearer ${body.tokens.accessToken}`)
      .send({ fullName: 'A' });

    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('BAD_REQUEST');
  });

  it('looks up another user by phone number', async () => {
    const { body: requester } = await registerUser();
    const { identity: recipientIdentity } = await registerUser();

    const res = await request(app)
      .get('/api/v1/users/lookup')
      .query({ phone: recipientIdentity.phone })
      .set('Authorization', `Bearer ${requester.tokens.accessToken}`);

    expect(res.status).toBe(200);
    expect(res.body.fullName).toBe(recipientIdentity.fullName);
    expect(res.body.phone).toBe(recipientIdentity.phone);
  });

  it('rejects looking up your own phone number', async () => {
    const { identity, body } = await registerUser();

    const res = await request(app)
      .get('/api/v1/users/lookup')
      .query({ phone: identity.phone })
      .set('Authorization', `Bearer ${body.tokens.accessToken}`);

    expect(res.status).toBe(400);
  });

  it('returns 404 for a phone number with no ZPay account', async () => {
    const { body } = await registerUser();
    const unknown = uniqueIdentity();

    const res = await request(app)
      .get('/api/v1/users/lookup')
      .query({ phone: unknown.phone })
      .set('Authorization', `Bearer ${body.tokens.accessToken}`);

    expect(res.status).toBe(404);
  });

  it('rejects an invalid phone number format on lookup', async () => {
    const { body } = await registerUser();

    const res = await request(app)
      .get('/api/v1/users/lookup')
      .query({ phone: '123' })
      .set('Authorization', `Bearer ${body.tokens.accessToken}`);

    expect(res.status).toBe(400);
  });
});
