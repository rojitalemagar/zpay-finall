import { compareSecret, generateOtpCode, hashSecret, hmac256, randomToken } from '../src/utils/password';

describe('password utils', () => {
  it('hashes a secret to something other than the plain value', async () => {
    const hash = await hashSecret('TestPass123');
    expect(hash).not.toBe('TestPass123');
    expect(hash.length).toBeGreaterThan(20);
  });

  it('verifies a matching secret and rejects a wrong one', async () => {
    const hash = await hashSecret('TestPass123');
    expect(await compareSecret('TestPass123', hash)).toBe(true);
    expect(await compareSecret('wrong-password', hash)).toBe(false);
  });

  it('produces a deterministic hmac for the same value and secret', () => {
    const a = hmac256('some-token', 'secret-key');
    const b = hmac256('some-token', 'secret-key');
    expect(a).toBe(b);
    expect(a).toMatch(/^[0-9a-f]{64}$/);
  });

  it('produces a different hmac for a different secret', () => {
    const a = hmac256('some-token', 'secret-key-one');
    const b = hmac256('some-token', 'secret-key-two');
    expect(a).not.toBe(b);
  });

  it('generates random tokens of the requested byte length', () => {
    const token = randomToken(16);
    expect(token).toMatch(/^[0-9a-f]{32}$/);
    expect(randomToken()).not.toBe(randomToken());
  });

  it('generates a 6-digit, zero-padded OTP code', () => {
    for (let i = 0; i < 20; i += 1) {
      const code = generateOtpCode();
      expect(code).toMatch(/^\d{6}$/);
    }
  });
});
