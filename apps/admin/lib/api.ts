import 'server-only';
import { redirect } from 'next/navigation';
import { readSession } from './session';

export type Membership = {
  plan: 'monthly' | 'yearly' | 'gift';
  active: boolean;
  endsAt: string;
  renews: boolean;
};
export type Account = {
  id: string;
  email: string;
  registeredAt: string;
  active: boolean;
  membership: Membership | null;
  giftEndsAt: string | null;
};
export type AuditEvent = {
  seq: number;
  action:
    | 'admin_created'
    | 'admin_reset'
    | 'admin_disabled'
    | 'login'
    | 'login_failed'
    | 'suspend'
    | 'restore'
    | 'gift'
    | 'gift_revoked';
  admin: string;
  user: { id: string; email: string } | null;
  reason: string;
  endsAt: string | null;
  createdAt: string;
};
export type Page<T> = { items: T[]; total: number; page: number; pageSize: number };
export type Overview = Record<
  'teachers' | 'recent' | 'suspended' | 'monthly' | 'yearly' | 'gift' | 'students' | 'guardians',
  number
>;
export type AccountDetail = { account: Account; events: AuditEvent[] };

export class ApiError extends Error {
  constructor(readonly status: number) {
    super('API answered ' + status);
  }
}

function baseUrl() {
  const url = new URL(process.env.DD_API_URL ?? 'http://127.0.0.1:3000/api/v1');
  if (url.protocol !== 'https:' && !['127.0.0.1', 'localhost'].includes(url.hostname))
    throw new Error('DD_API_URL must use HTTPS');
  return url.href.replace(/\/$/, '');
}

/** One request without a session. Only the login needs this. */
export async function send(path: string, init: { token?: string; body?: object; method?: string } = {}) {
  const { token, body, method = body ? 'POST' : 'GET' } = init;
  let response: Response;
  try {
    response = await fetch(baseUrl() + path, {
      method,
      cache: 'no-store',
      signal: AbortSignal.timeout(15_000),
      headers: {
        ...(body && { 'content-type': 'application/json' }),
        ...(token && { authorization: 'Bearer ' + token }),
      },
      body: body && JSON.stringify(body),
    });
  } catch {
    throw new ApiError(503);
  }
  if (!response.ok) throw new ApiError(response.status);
  return response.status === 204 ? null : await response.json();
}

/** The API decides on every request whether the session is still valid. */
export async function api<T>(path: string, body?: object): Promise<T> {
  const token = await readSession();
  if (!token) redirect('/login');
  try {
    return (await send(path, { token, body })) as T;
  } catch (error) {
    if (error instanceof ApiError && error.status === 401) redirect('/login?ended=1');
    throw error;
  }
}
