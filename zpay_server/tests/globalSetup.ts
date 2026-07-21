import { execSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { TEST_ENV } from './testEnv';

const dbFile = path.join(__dirname, '..', 'prisma', 'test.db');

export default async function globalSetup(): Promise<void> {
  for (const suffix of ['', '-journal']) {
    const file = dbFile + suffix;
    if (fs.existsSync(file)) fs.unlinkSync(file);
  }

  const env = { ...process.env, ...TEST_ENV };
  const cwd = path.join(__dirname, '..');

  execSync('npx prisma migrate deploy', { cwd, env, stdio: 'inherit' });
  execSync('npx ts-node prisma/seed.ts', { cwd, env, stdio: 'inherit' });
}
