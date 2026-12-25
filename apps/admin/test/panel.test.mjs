import { deepStrictEqual, equal, match, ok } from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { createServer } from 'node:http';
import { after, before, beforeEach, test } from 'node:test';

// Runs the built panel against a stand-in API. Run `npm run build` first.
const token = 'a'.repeat(64);
const id = '7d3f0f1e-1111-4222-8333-444455556666';
const account = {
  id,
  email: 'ogretmen@example.test',
  registeredAt: '2026-12-01T09:00:00.000Z',
  active: true,
  membership: { plan: 'gift', active: true, endsAt: '2099-01-31T20:59:59.999Z', renews: false },
  giftEndsAt: '2099-01-31T20:59:59.999Z',
};
const event = {
  seq: 1,
  action: 'suspend',
  admin: 'yonetici@example.test',
  user: { id, email: account.email },
  reason: '<script>alert(1)</script>',
  endsAt: null,
  createdAt: '2026-12-25T21:30:00.000Z',
};
const answers = {
  '/admin/me': { email: 'yonetici@example.test' },
  '/admin/overview': {
    teachers: 1204, recent: 3, suspended: 1, monthly: 4, yearly: 5, gift: 6, students: 7, guardians: 8,
  },
  '/admin/accounts': { items: [account], total: 60, page: 2, pageSize: 25 },
  '/admin/audit': { items: [event], total: 1, page: 1, pageSize: 25 },
  ['/admin/accounts/' + id]: { account, events: [event] },
};
let calls = [];
let refuse = 0;
let refuseWrites = 0;

const api = createServer(async (req, res) => {
  let body = '';
  for await (const part of req) body += part;
  const url = new URL(req.url, 'http://api');
  const path = url.pathname.replace('/api/v1', '');
  calls.push({ method: req.method, path, query: url.search, token: req.headers.authorization, body: body && JSON.parse(body) });
  const reply = (status, data) => res.writeHead(status, { 'content-type': 'application/json' }).end(JSON.stringify(data));
  if (refuse) return reply(refuse, { code: 'X' });
  if (path === '/admin/login') return reply(200, { token });
  if (req.headers.authorization !== 'Bearer ' + token) return reply(401, { code: 'UNAUTHORIZED' });
  if (path === '/admin/logout') return res.writeHead(204).end();
  if (req.method === 'POST' && refuseWrites) return reply(refuseWrites, { code: 'X' });
  if (req.method === 'POST') return reply(200, answers['/admin/accounts/' + id]);
  return answers[path] ? reply(200, answers[path]) : reply(404, { code: 'ACCOUNT_NOT_FOUND' });
});

let panel;
let base;
before(async () => {
  api.listen(0, '127.0.0.1');
  await once(api, 'listening');
  const free = createServer().listen(0, '127.0.0.1');
  await once(free, 'listening');
  const { port } = free.address();
  free.close();
  base = 'http://127.0.0.1:' + port;
  panel = spawn(process.execPath, ['node_modules/next/dist/bin/next', 'start', '-H', '127.0.0.1', '-p', String(port)], {
    env: {
      ...process.env,
      NEXT_TELEMETRY_DISABLED: '1',
      DD_API_URL: `http://127.0.0.1:${api.address().port}/api/v1`,
    },
    stdio: 'ignore',
  });
  for (let i = 0; i < 100; i++) {
    if (await fetch(base + '/login').then((r) => r.ok, () => false)) return;
    await new Promise((resolve) => setTimeout(resolve, 100));
  }
  throw new Error('The panel did not start');
});
after(() => {
  panel?.kill();
  api.close();
  api.closeAllConnections();
});
beforeEach(() => {
  calls = [];
  refuse = 0;
});

const cookie = 'dd_admin=' + token;
const get = (path, headers = { cookie }) => fetch(base + path, { headers, redirect: 'manual' });

/** Sends a form of the page the way a browser without scripts does. */
async function submit(path, button, fields, { headers = { cookie }, origin = base, fail = 0 } = {}) {
  const html = await (await get(path, headers)).text();
  const form = html.match(/<form.*?<\/form>/gs).find((part) => part.includes('>' + button + '</button>'));
  ok(form, 'No form with ' + button);
  const data = new FormData();
  for (const [input] of form.matchAll(/<input type="hidden"[^>]*>/g)) {
    const value = (name) =>
      (input.match(new RegExp(` ${name}="([^"]*)"`))?.[1] ?? '').replaceAll('&quot;', '"').replaceAll('&amp;', '&');
    data.append(value('name'), value('value'));
  }
  for (const [name, value] of Object.entries(fields)) data.append(name, value);
  calls = [];
  refuseWrites = fail;
  return fetch(base + path, { method: 'POST', body: data, redirect: 'manual', headers: { ...headers, origin } });
}

test('without a session every page leads to the login', async () => {
  for (const path of ['/', '/accounts', '/accounts/' + id, '/audit']) {
    const res = await get(path, {});
    equal(res.status, 307, path);
    equal(res.headers.get('location'), '/login');
  }
  equal(calls.length, 0);
  const ended = await get('/', { cookie: 'dd_admin=' + 'b'.repeat(64) });
  equal(ended.headers.get('location'), '/login?ended=1');
});

test('the login keeps the token away from the page', async () => {
  const fields = { email: 'yonetici@example.test', password: 'synthetic-password', code: '123 456' };
  const res = await submit('/login', 'Giriş yap', fields, { headers: {} });
  equal(res.status, 303);
  equal(res.headers.get('location'), '/');
  const set = res.headers.get('set-cookie');
  for (const part of ['dd_admin=' + token, 'HttpOnly', 'Secure', 'SameSite=strict', 'Max-Age=43200'])
    ok(set.includes(part), part);
  deepStrictEqual(calls[0].body, { ...fields, code: '123456' });

  refuse = 401;
  const wrong = await submit('/login', 'Giriş yap', fields, { headers: {} });
  const html = await wrong.text();
  match(html, /Bilgiler doğrulanamadı/);
  ok(!html.includes(fields.password));
  equal(wrong.headers.get('set-cookie'), null);
});

test('pages show the records as text and never the token', async () => {
  for (const [path, expected] of [
    ['/', '1.204'],
    ['/accounts?q=ogretmen&status=plus&page=2', 'Hediye, 31 Ocak 2099 tarihinde biter'],
    ['/accounts/' + id, 'Hediyeyi geri al'],
    // Shown in the time of Türkiye.
    ['/audit', '26 Ara 2026 00:30'],
  ]) {
    const res = await get(path);
    equal(res.status, 200, path);
    const html = await res.text();
    ok(html.includes(expected), path + ' lacks ' + expected);
    ok(!html.includes(token), path);
    ok(!html.includes(event.reason), path);
  }
  deepStrictEqual(
    calls.find((c) => c.path === '/admin/accounts').query,
    '?q=ogretmen&status=plus&page=2',
  );
  // Values that the API would refuse fall back to the defaults.
  equal((await get('/accounts?status=x&page=-1&q=a&q=b')).status, 200);
  equal(calls.at(-1).query, '?q=a&status=all&page=1');
  equal((await get('/accounts/abc')).status, 404);
  equal((await get('/accounts/' + id.replace('7', '8'))).status, 404);
});

test('scripts need the nonce of the answer', async () => {
  const res = await get('/login', {});
  const policy = res.headers.get('content-security-policy');
  const nonce = policy.match(/'nonce-([^']+)'/)[1];
  ok(!policy.includes('unsafe'));
  const html = await res.text();
  const scripts = html.match(/<script[^>]*>/g);
  ok(scripts.length);
  for (const script of scripts) ok(script.includes(`nonce="${nonce}"`), script);
  const again = await get('/login', {});
  ok(!again.headers.get('content-security-policy').includes(nonce));
  equal(res.headers.get('x-frame-options'), 'DENY');
  equal(res.headers.get('x-powered-by'), null);
});

test('changes reach the API with their reason', async () => {
  const path = '/accounts/' + id;
  const change = async (button, fields, expected) => {
    const res = await submit(path, button, fields);
    equal(res.status, 303);
    equal(res.headers.get('location'), path + '?done=1');
    const [sent] = calls.filter((c) => c.method === 'POST');
    deepStrictEqual([sent.path, sent.body, sent.token], [...expected, 'Bearer ' + token]);
  };
  const reason = 'Deneme';
  await change('Hesabı dondur', { reason }, [`/admin${path}/suspend`, { reason }]);
  await change('Hediyeyi geri al', { reason }, [`/admin${path}/gift/revoke`, { reason }]);
  const gift = { reason, until: '2099-02-01' };
  await change('Hediye süresini değiştir', gift, [`/admin${path}/gift`, gift]);
  match(await (await get(path + '?done=1')).text(), /role="status"[^>]*>Kaydedildi\./);

  const late = await submit(path, 'Hesabı dondur', { reason: 'Yarış' }, { fail: 409 });
  match(await late.text(), /Hesabın durumu bu arada değişmiş/);
});

test('another site cannot send a change', async () => {
  const res = await submit('/accounts/' + id, 'Hesabı dondur', { reason: 'Deneme' }, { origin: 'https://example.test' });
  ok(res.status >= 400);
  equal(calls.filter((c) => c.method === 'POST').length, 0);
});

test('logout ends the session and removes the cookie', async () => {
  const res = await submit('/', 'Çıkış yap', {});
  equal(res.headers.get('location'), '/login');
  match(res.headers.get('set-cookie'), /dd_admin=;/);
  deepStrictEqual(calls.map((c) => [c.method, c.path]), [['POST', '/admin/logout']]);
});

test('an unreachable API is told without details', async () => {
  refuse = 500;
  const res = await get('/audit');
  const html = await res.text();
  ok(!html.includes('API answered') && !html.includes('127.0.0.1'));
});
