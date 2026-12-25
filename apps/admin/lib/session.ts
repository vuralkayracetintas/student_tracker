import 'server-only';
import { cookies } from 'next/headers';

const name = 'dd_admin';

export const readSession = async () => (await cookies()).get(name)?.value;

/** Scripts and other sites never see the token. The API ends the session. */
export async function writeSession(token: string) {
  (await cookies()).set(name, token, {
    httpOnly: true,
    sameSite: 'strict',
    secure: process.env.NODE_ENV === 'production',
    path: '/',
    maxAge: 12 * 60 * 60,
  });
}

export const clearSession = async () => (await cookies()).delete(name);
