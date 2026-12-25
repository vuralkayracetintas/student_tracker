'use server';
import { redirect } from 'next/navigation';
import { api, ApiError, send } from '@/lib/api';
import { clearSession, readSession, writeSession } from '@/lib/session';
import { failures, loginFailures, text } from '@/lib/text';

/** Only a refusal comes back. A success leads to another page. */
export type Result = { message: string; values?: Record<string, string> } | null;

const field = (form: FormData, name: string) => {
  const value = form.get(name);
  return typeof value === 'string' ? value : '';
};
const refused = (error: unknown, known: Record<number, string>) => {
  if (!(error instanceof ApiError)) throw error;
  return known[error.status] ?? text.failed;
};

export async function login(_: Result, form: FormData): Promise<Result> {
  const email = field(form, 'email');
  try {
    const { token } = await send('/admin/login', {
      body: { email, password: field(form, 'password'), code: field(form, 'code').replace(/\s/g, '') },
    });
    await writeSession(token);
  } catch (error) {
    return { message: refused(error, loginFailures), values: { email } };
  }
  redirect('/');
}

export async function logout() {
  const token = await readSession();
  // The cookie goes even when the API cannot be reached.
  if (token) await send('/admin/logout', { token, method: 'POST' }).catch(() => null);
  await clearSession();
  redirect('/login');
}

const paths = { suspend: '/suspend', restore: '/restore', gift: '/gift', revoke: '/gift/revoke' };
export type Change = keyof typeof paths;

export async function change(_: Result, form: FormData): Promise<Result> {
  const id = field(form, 'id');
  const kind = field(form, 'kind') as Change;
  const reason = field(form, 'reason');
  const until = field(form, 'until');
  if (!Object.hasOwn(paths, kind) || !/^[0-9a-f-]{36}$/.test(id))
    return { message: failures[404] };
  try {
    await api(`/admin/accounts/${id}${paths[kind]}`, { reason, ...(kind === 'gift' && { until }) });
  } catch (error) {
    return { message: refused(error, failures), values: { reason, until } };
  }
  redirect(`/accounts/${id}?done=1`);
}
