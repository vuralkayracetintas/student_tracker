import type { Metadata } from 'next';
import { text } from '@/lib/text';
import { LoginForm } from './form';

export const metadata: Metadata = { title: text.loginTitle };

export default async function LoginPage({ searchParams }: PageProps<'/login'>) {
  const { ended } = await searchParams;
  return (
    <main className="alone">
      <p className="brand">{text.brand}</p>
      <h1>{text.loginTitle}</h1>
      <p className="muted">{ended ? text.ended : text.loginInfo}</p>
      <LoginForm />
    </main>
  );
}
