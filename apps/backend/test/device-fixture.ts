// Synthetic verified account for a single local device test. Never use a shared DB.
import { randomUUID } from 'node:crypto';
import { writeFile } from 'node:fs/promises';
import { hash } from 'argon2';
import { Database } from '../src/auth/database';
import { secret } from '../src/auth/session';

async function main() {
  const target = new URL(process.env.DD_TEST_DATABASE_URL ?? '');
  const endpoint = new URL(process.env.DD_API_URL ?? '');
  const output = process.argv[2];
  if (
    target.hostname !== '127.0.0.1' ||
    target.pathname !== '/dd_test' ||
    target.search ||
    !['127.0.0.1', '10.0.2.2'].includes(endpoint.hostname) ||
    !output
  ) {
    throw new Error('Expected local test services and an unused output file');
  }
  process.env.DATABASE_URL = target.href;
  const db = new Database();
  const email = randomUUID() + '@example.test';
  const password = secret(16);
  const recipient = randomUUID() + '@example.test';
  const recipientPassword = secret(16);
  try {
    await db.user.create({ data: { email, passwordHash: await hash(password) } });
    if (process.env.DD_TEST_INVITATIONS === '1') {
      await db.user.create({ data: { email: recipient, passwordHash: await hash(recipientPassword) } });
    }
    await writeFile(
      output,
      JSON.stringify({
        ...(process.env.DD_TEST_INVITATIONS === '1' && {
          DD_RECIPIENT: recipient, DD_RECIPIENT_PASSWORD: recipientPassword,
        }),
        DD_API_URL: endpoint.href,
        DD_FIXTURE_EMAIL: email,
        DD_FIXTURE_PASSWORD: password,
      }),
      { flag: 'wx', mode: 0o600 },
    );
  } finally {
    await db.$disconnect();
  }
}

main().catch(() => {
  process.exitCode = 1;
});
