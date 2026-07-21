import pino from 'pino';
import { Writable } from 'node:stream';

describe('logger redaction', () => {
  it('censors the authorization header and cookies instead of logging them verbatim', () => {
    const lines: string[] = [];
    const stream = new Writable({
      write(chunk, _enc, callback) {
        lines.push(chunk.toString());
        callback();
      },
    });

    const testLogger = pino(
      {
        redact: {
          paths: ['req.headers.authorization', 'req.headers.cookie', 'res.headers["set-cookie"]'],
          censor: '[REDACTED]',
        },
      },
      stream,
    );

    testLogger.info({
      req: { headers: { authorization: 'Bearer super-secret-token', cookie: 'session=abc123' } },
    });

    const logged = JSON.parse(lines[0]!);
    expect(logged.req.headers.authorization).toBe('[REDACTED]');
    expect(logged.req.headers.cookie).toBe('[REDACTED]');
  });
});
