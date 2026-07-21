import jwt from 'jsonwebtoken';
import { refreshTokenExpiry, signAccessToken, verifyAccessToken } from '../src/utils/jwt';

describe('jwt utils', () => {
  it('signs a token that verifies back to the same user id', () => {
    const token = signAccessToken('user-123');
    const payload = verifyAccessToken(token);
    expect(payload.sub).toBe('user-123');
  });

  it('rejects a token signed with a different secret', () => {
    const forged = jwt.sign({ sub: 'user-123' }, 'not-the-real-secret', { expiresIn: '15m' });
    expect(() => verifyAccessToken(forged)).toThrow();
  });

  it('rejects a malformed token', () => {
    expect(() => verifyAccessToken('not-a-real-token')).toThrow();
  });

  it('rejects an expired token', () => {
    const expired = jwt.sign({ sub: 'user-123' }, process.env.JWT_ACCESS_SECRET!, { expiresIn: -10 });
    expect(() => verifyAccessToken(expired)).toThrow();
  });

  it('sets the refresh token expiry roughly 30 days out', () => {
    const now = Date.now();
    const expiry = refreshTokenExpiry().getTime();
    const days = (expiry - now) / (1000 * 60 * 60 * 24);
    expect(days).toBeGreaterThan(29.9);
    expect(days).toBeLessThan(30.1);
  });
});
