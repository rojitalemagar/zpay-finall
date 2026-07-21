export const TEST_ENV = {
  NODE_ENV: 'test',
  DATABASE_URL: 'file:./test.db',
  JWT_ACCESS_SECRET: 'test-access-secret-not-for-production',
  JWT_REFRESH_SECRET: 'test-refresh-secret-not-for-production',
  CORS_ORIGIN: '',
  PORT: '4001',
} as const;

export function applyTestEnv(): void {
  for (const [key, value] of Object.entries(TEST_ENV)) {
    process.env[key] = value;
  }
}
