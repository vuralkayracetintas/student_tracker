import { deepStrictEqual, equal, rejects, throws } from 'node:assert/strict';
import { test } from 'node:test';
import { ThrottlerException } from '@nestjs/throttler';
import { PasswordWork } from '../src/auth/password-work';
import { AuthService } from '../src/auth/auth.service';
import { Database } from '../src/auth/database';
import { Mailbox } from '../src/auth/mailbox';
import { HttpException } from '@nestjs/common';
import { trustedProxies } from '../src/create-app';
import { verification, credentials, parse, selection, workspace } from '../src/auth/contracts';
import { openapi } from '../src/auth/openapi';
import { idleLimit } from '../src/auth/session';

test('forwarded addresses are trusted only through explicitly configured proxy IPs', () => {
  equal(trustedProxies(), false);
  deepStrictEqual(trustedProxies('127.0.0.1, ::1'), ['127.0.0.1', '::1']);
  for (const value of ['true', '0.0.0.0/0', '1', '*']) throws(() => trustedProxies(value));
});

test('a burst also checks the password for each unknown address', async () => {
  const db = { user: { findUnique: async () => null } } as unknown as Database;
  const auth = new AuthService(db, {} as Mailbox);
  const results = await Promise.all(Array.from({ length: 5 }, (_, i) =>
    auth.login('missing' + i + '@example.test', 'synthetic-password')
      .catch((error: HttpException) => error.getStatus()),
  ));
  deepStrictEqual(results, [401, 401, 401, 401, 401]);
});

test('password work runs four at a time, waits FIFO and releases slots on failure', async () => {
  const pool = new PasswordWork();
  const order: number[] = [];
  let release!: () => void;
  const gate = new Promise<void>((resolve) => { release = resolve; });
  const all = Array.from({ length: 36 }, (_, i) => pool.run(async () => {
    order.push(i);
    await gate;
    if (i === 0) throw new Error('synthetic failure');
  }));
  await rejects(pool.run(async () => undefined), ThrottlerException);
  deepStrictEqual(order, [0, 1, 2, 3]);
  release();
  const results = await Promise.allSettled(all);
  equal(results.filter((item) => item.status === 'rejected').length, 1);
  deepStrictEqual(order, Array.from({ length: 36 }, (_, i) => i));
  equal(await pool.run(async () => 1), 1);
});

test('timed out work is removed and cannot execute later', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const pool = new PasswordWork();
  let release!: () => void;
  const gate = new Promise<void>((resolve) => { release = resolve; });
  const active = Array.from({ length: 4 }, () => pool.run(() => gate));
  let started = false;
  const expired = rejects(pool.run(async () => { started = true; }), ThrottlerException);
  t.mock.timers.tick(2000);
  await expired;
  release();
  await Promise.all(active);
  equal(started, false);
});

test('pending mail capacity is bounded and accepted jobs drain on close', async () => {
  let release!: () => void;
  const gate = new Promise<void>((resolve) => { release = resolve; });
  const db = {
    user: { findUnique: async () => gate },
    challenge: { deleteMany: async () => undefined },
  } as unknown as Database;
  const auth = new AuthService(db, {
    checkAvailability: async () => undefined,
    deliver: async () => { throw new Error('unexpected delivery'); },
  });
  const send = () => auth.request('missing@example.test', 'reset');
  for (let i = 0; i < 64; i++) await send();
  await rejects(send(), ThrottlerException);
  let drained = false;
  const closing = auth.onModuleDestroy().then(() => { drained = true; });
  await rejects(send(), (error: HttpException) => error.getStatus() === 503);
  equal(drained, false);
  release();
  await closing;
  equal(drained, true);
});

test('normalize address without changing password', () => {
  const password = '  example-abc   ';
  deepStrictEqual(parse(credentials, { email: ' A@example.TEST ', password }), {
    email: 'a@example.test',
    password,
  });
  throws(() => parse(credentials, { email: 'a@example.test', password: 'short' }));
});

test('reject extra authority, empty names and non-product roles', () => {
  throws(() => parse(workspace, { name: ' A ', ownerId: 'injected' }));
  throws(() => parse(workspace, { name: '  ' }));
  throws(() =>
    parse(selection, { membershipId: '90fe1ba5-9296-4e15-9160-434f149ba187', role: 'admin' }),
  );
  equal(idleLimit, 2592000000);
});

test('API v1 contract includes public authentication and protected context', () => {
  equal(Object.keys(openapi.paths).length, 78);
  // A new path is protected unless it is listed here on purpose.
  const open = [
    '/health',
    '/auth/register',
    '/auth/verify-email',
    '/auth/login',
    '/auth/password/forgot',
    '/auth/password/reset',
    '/admin/login',
  ];
  for (const [path, methods] of Object.entries(openapi.paths)) {
    const security = open.includes(path)
      ? []
      : path.startsWith('/admin/')
        ? [{ admin: [] }]
        : [{ bearer: [] }];
    for (const op of Object.values(methods)) deepStrictEqual(op.security, security, path);
  }
  deepStrictEqual(openapi.paths['/me/context'].put.security, [{ bearer: [] }]);
  deepStrictEqual(openapi.paths['/auth/register'].post.security, []);
  equal(openapi.servers[0].url, '/api/v1');
  const schema = openapi.paths['/auth/verify-email'].post.requestBody!.content['application/json'];
  deepStrictEqual(schema.schema.required, ['code', 'password']);
  deepStrictEqual(parse(verification, schema.example), schema.example);
  const attendanceOp = openapi.paths['/lessons/{id}/attendance'].post as any;
  equal(attendanceOp.responses[413].description, 'PAYLOAD_TOO_LARGE');
  equal('lessonIds' in attendanceOp.responses[409].content['application/json'].schema.properties, true);
  const materialSchema = (openapi.paths['/classroom/materials'].post as any).requestBody.content[
    'application/json'
  ].schema;
  equal(typeof materialSchema.description, 'string');
  equal(typeof materialSchema.properties.image.description, 'string');
  const groupSchema = (openapi.paths['/classroom/groups'].post as any).requestBody.content[
    'application/json'
  ].schema;
  equal(typeof groupSchema.properties.students.description, 'string');
  const body = (path: string) => (openapi.paths as any)[path].post.requestBody.content['application/json'].schema;
  const priceSchema = body('/lessons/{id}/transition').oneOf.find(
    (option: any) => option.properties.action.const === 'price',
  );
  equal(priceSchema.description.includes('rate must be positive'), true);
  equal(body('/lessons').description, priceSchema.description);
  equal(typeof body('/lessons/hours').description, 'string');
});
