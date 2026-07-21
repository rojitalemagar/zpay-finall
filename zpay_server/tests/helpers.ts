import request from 'supertest';
import { createApp } from '../src/app';

export const app = createApp();

let counter = 0;

/** Generates a unique-per-test phone/email pair so tests never collide on unique constraints. */
export function uniqueIdentity() {
  counter += 1;
  const suffix = `${Date.now()}${counter}`.slice(-8).padStart(8, '0');
  return {
    fullName: `Test User ${counter}`,
    phone: `98${suffix}`,
    email: `test.user.${counter}.${Date.now()}@zpay.test`,
    password: 'TestPass123',
  };
}

export async function registerUser() {
  const identity = uniqueIdentity();
  const res = await request(app).post('/api/v1/auth/register').send(identity);
  return { identity, body: res.body as { user: { id: string }; tokens: { accessToken: string; refreshToken: string } } };
}

export async function registerVerifiedUserWithPin(pin = '1234') {
  const { identity, body } = await registerUser();
  const accessToken = body.tokens.accessToken;

  await request(app).post('/api/v1/auth/pin').set('Authorization', `Bearer ${accessToken}`).send({ pin });

  return { identity, accessToken, refreshToken: body.tokens.refreshToken, userId: body.user.id };
}
