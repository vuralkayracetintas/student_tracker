import { deepStrictEqual, equal, ok } from 'node:assert/strict';
import { test } from 'node:test';
import { openapi } from '../src/auth/openapi';
import { searchKey, studentInput, studentQuery } from '../src/students/contracts';

test('student fields are bounded, trimmed and cannot set ownership or account links', () => {
  const valid = { fullName: 'Örnek Öğrenci', subject: 'Fizik' };
  deepStrictEqual(studentInput.parse({ ...valid, subject: ' Fizik ' }), valid);
  for (const extra of [
    { fullName: '  ' }, { subject: '' }, { grade: 'a'.repeat(41) }, { goal: 'a'.repeat(301) },
    { subject: 'A\nB' }, { workspaceId: 'x' }, { userId: 'x' }, { email: 'a@example.test' },
    { requestId: 'invalid' },
  ]) equal(studentInput.safeParse({ ...valid, ...extra }).success, false);
  equal(studentInput.safeParse({ fullName: valid.fullName }).success, false);
  equal(studentInput.safeParse({ subject: valid.subject }).success, false);
  equal(searchKey('IŞIK  İPEK'), 'isik ipek');
  equal(searchKey('ÇĞIİÖŞÜ çğıiöşü'), 'cgiiosu cgiiosu');
  equal(searchKey('Şule'.normalize('NFD')), 'sule');
  for (const page of ['0', '1.2', '-1', '1000000', ['1']]) {
    equal(studentQuery.safeParse({ page }).success, false);
  }
});

test('OpenAPI requires bearer authentication for all student operations', () => {
  const paths = JSON.parse(JSON.stringify(openapi.paths));
  for (const op of [paths['/students'].get, paths['/students'].post, paths['/students/{id}'].get]) {
    deepStrictEqual(op.security, [{ bearer: [] }]);
    for (const status of [400, 401, 403, 429]) ok(op.responses[status]);
    deepStrictEqual(op.responses[400].content['application/json'].schema.properties.code.enum,
      ['INVALID_INPUT', 'REQUEST_FAILED']);
  }
  ok(paths['/students/{id}'].get.responses[404]);
  equal(paths['/students'].post.responses[409].content['application/json'].example.code,
    'REQUEST_CONFLICT');
  deepStrictEqual(paths['/students'].post.requestBody.content['application/json'].schema.required,
    ['fullName', 'subject']);
});
