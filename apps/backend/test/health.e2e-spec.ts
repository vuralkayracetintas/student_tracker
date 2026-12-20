import { deepStrictEqual, equal, match } from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { createApp } from '../src/create-app';

let app: Awaited<ReturnType<typeof createApp>>;
let baseUrl: string;

before(async () => {
  app = await createApp();
  await app.listen(0, '127.0.0.1');
  baseUrl = await app.getUrl();
});

after(async () => {
  await app?.close();
});

test('GET /api/v1/health returns 200 and the exact JSON contract', async () => {
  const response = await fetch(`${baseUrl}/api/v1/health`);
  equal(response.status, 200);
  match(response.headers.get('content-type') ?? '', /^application\/json\b/);
  equal(response.headers.get('cache-control'), 'no-store');
  equal(response.headers.has('x-powered-by'), false);
  deepStrictEqual(await response.json(), { status: 'ok' });
});

test('GET /health is not exposed outside the API prefix', async () => {
  const response = await fetch(`${baseUrl}/health`);
  equal(response.status, 404);
});

test('POST /api/v1/health is not registered', async () => {
  const response = await fetch(`${baseUrl}/api/v1/health`, { method: 'POST' });
  equal(response.status, 404);
});

test('GET /api/v2/health is not registered', async () => {
  const response = await fetch(`${baseUrl}/api/v2/health`);
  equal(response.status, 404);
});
