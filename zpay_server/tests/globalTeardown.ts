import fs from 'node:fs';
import path from 'node:path';

const dbFile = path.join(__dirname, '..', 'prisma', 'test.db');

export default async function globalTeardown(): Promise<void> {
  // Best-effort cleanup: on Windows the SQLite file can still be held open by a Prisma
  // client in a test worker's module registry for a moment after tests finish. The next
  // globalSetup run deletes any stale file before migrating, so a failure here is harmless.
  for (const suffix of ['', '-journal']) {
    const file = dbFile + suffix;
    try {
      if (fs.existsSync(file)) fs.unlinkSync(file);
    } catch {
      // ignored -- see comment above
    }
  }
}
