import { api } from '@/lib/api';
import { text } from '@/lib/text';
import { logout } from '../actions';
import { Menu } from './menu';

export default async function PanelLayout({ children }: LayoutProps<'/'>) {
  const { email } = await api<{ email: string }>('/admin/me');
  return (
    <>
      <header>
        <p className="brand">
          {text.brand} <span>{text.panel}</span>
        </p>
        <Menu />
        <form action={logout}>
          <span className="muted">{email}</span>
          <button className="plain">{text.logout}</button>
        </form>
      </header>
      <main>{children}</main>
    </>
  );
}
