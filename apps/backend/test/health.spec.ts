import { deepStrictEqual } from 'node:assert/strict';
import { test } from 'node:test';
import { HealthController } from '../src/health/health.controller';

test('health check returns only the public status', () => {
  const controller = new HealthController();
  deepStrictEqual(controller.check(), { status: 'ok' });
});
