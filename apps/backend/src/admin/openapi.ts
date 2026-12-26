import { z } from 'zod';
import { membership } from '../subscription/openapi';
import * as input from './contracts';

const time = z.iso.datetime();
const count = z.int().nonnegative();
const account = z.strictObject({
  id: z.uuid(),
  email: z.email(),
  registeredAt: time,
  active: z.boolean(),
  membership,
  giftEndsAt: time.nullable().describe('Also set while a purchase hides the gift in membership.'),
});
const event = z.strictObject({
  seq: z.int(),
  action: z.enum([
    'admin_created',
    'admin_reset',
    'admin_disabled',
    'login',
    'login_failed',
    'suspend',
    'restore',
    'gift',
    'gift_revoked',
  ]),
  admin: z.email(),
  user: z.strictObject({ id: z.uuid(), email: z.email() }).nullable(),
  reason: z.string(),
  endsAt: time.nullable().describe('The end of the gift that was given or taken back.'),
  createdAt: time,
});
const page = <T extends z.ZodType>(item: T) =>
  z.strictObject({
    items: z.array(item),
    total: count,
    page: z.int().positive(),
    pageSize: z.literal(input.pageSize),
  });

export const overview = z.strictObject({
  teachers: count,
  recent: count.describe('Teachers who registered in the last 30 days.'),
  suspended: count,
  monthly: count,
  yearly: count,
  gift: count.describe('Gifts of teachers without a current purchase.'),
  students: count,
  guardians: count,
});
export const accounts = page(account);
export const accountDetail = z.strictObject({ account, events: z.array(event) });
export const audit = page(event);

const errors = {
  400: 'INVALID_INPUT',
  401: 'UNAUTHORIZED',
  404: 'ACCOUNT_NOT_FOUND',
  409: 'ACCOUNT_CONFLICT',
  429: 'RATE_LIMITED',
  500: 'REQUEST_FAILED',
  503: 'DATABASE_UNAVAILABLE',
};
const json = (schema: z.ZodType, io: 'input' | 'output' = 'output') => ({
  'application/json': { schema: z.toJSONSchema(schema, { io }) },
});

function operation(
  operationId: string,
  options: { id?: boolean; query?: z.ZodObject; body?: z.ZodType; result?: z.ZodType; open?: boolean },
) {
  const { id, query, body, result, open } = options;
  return {
    operationId,
    security: open ? [] : [{ admin: [] }],
    parameters: [
      ...(id
        ? [{ name: 'id', in: 'path', required: true, schema: z.toJSONSchema(input.accountId) }]
        : []),
      ...Object.entries(query?.shape ?? {}).map(([name, schema]) => ({
        name,
        in: 'query',
        required: false,
        schema: z.toJSONSchema(schema as z.ZodType, { io: 'input' }),
      })),
    ],
    ...(body && { requestBody: { required: true, content: json(body, 'input') } }),
    responses: {
      ...(result
        ? { 200: { description: 'OK', content: json(result) } }
        : { 204: { description: 'No content' } }),
      ...Object.fromEntries(
        Object.entries(errors).map(([status, code]) => {
          // Only the login needs DD_ADMIN_KEY.
          const codes = open && status === '503' ? [code, 'ADMIN_UNAVAILABLE'] : [code];
          return [
            status,
            { description: codes.join(', '), content: json(z.strictObject({ code: z.enum(codes) })) },
          ];
        }),
      ),
    },
  };
}

const write = (operationId: string, body: z.ZodType) => ({
  post: operation(operationId, { id: true, body, result: accountDetail }),
});

/** Opened only by an administrator session, which opens nothing else. */
export const adminPaths = {
  '/admin/login': {
    post: operation('adminLogin', {
      open: true,
      body: input.login,
      result: z.strictObject({ token: z.string() }),
    }),
  },
  '/admin/logout': { post: operation('adminLogout', {}) },
  '/admin/me': { get: operation('adminMe', { result: z.strictObject({ email: z.email() }) }) },
  '/admin/overview': { get: operation('adminOverview', { result: overview }) },
  '/admin/audit': { get: operation('adminAudit', { query: input.auditQuery, result: audit }) },
  '/admin/accounts': {
    get: operation('adminAccounts', { query: input.accountQuery, result: accounts }),
  },
  '/admin/accounts/{id}': { get: operation('adminAccount', { id: true, result: accountDetail }) },
  '/admin/accounts/{id}/suspend': write('suspendAccount', input.reasoned),
  '/admin/accounts/{id}/restore': write('restoreAccount', input.reasoned),
  '/admin/accounts/{id}/gift': write('giftPlus', input.giftInput),
  '/admin/accounts/{id}/gift/revoke': write('revokeGift', input.reasoned),
};
