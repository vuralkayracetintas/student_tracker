import type { Metadata } from 'next';
import Link from 'next/link';
import { api, type Account, type Page } from '@/lib/api';
import { pageOf, searchOf, statuses, statusOf } from '@/lib/query';
import { day, membershipText, text } from '@/lib/text';
import { Pager, Status } from '../parts';

export const metadata: Metadata = { title: text.accounts };
const labels = { all: text.all, active: text.active, suspended: text.suspended, plus: text.plusOnly };

export default async function AccountsPage({ searchParams }: PageProps<'/accounts'>) {
  const params = await searchParams;
  const q = searchOf(params.q);
  const status = statusOf(params.status);
  const query = (page: number) => new URLSearchParams({ q, status, page: String(page) }).toString();
  const { items, total, page, pageSize } = await api<Page<Account>>(
    '/admin/accounts?' + query(pageOf(params.page)),
  );
  return (
    <>
      <h1>{text.accounts}</h1>
      <form className="filters" key={q + status}>
        <label>
          {text.search}
          <input name="q" type="search" defaultValue={q} maxLength={254} />
        </label>
        <label>
          {text.status}
          <select name="status" defaultValue={status}>
            {statuses.map((value) => (
              <option key={value} value={value}>
                {labels[value]}
              </option>
            ))}
          </select>
        </label>
        <button>{text.find}</button>
      </form>
      {items.length ? (
        <div className="scroll">
          <table>
            <thead>
              <tr>
                <th>{text.email}</th>
                <th>{text.status}</th>
                <th>{text.membership}</th>
                <th>{text.registered}</th>
              </tr>
            </thead>
            <tbody>
              {items.map((item) => (
                <tr key={item.id}>
                  <td>
                    <Link href={'/accounts/' + item.id}>{item.email}</Link>
                  </td>
                  <td>
                    <Status active={item.active} />
                  </td>
                  <td>{membershipText(item.membership)}</td>
                  <td>{day(item.registeredAt)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : (
        <p className="card">{text.noAccounts}</p>
      )}
      <Pager page={page} total={total} size={pageSize} href={(next) => '/accounts?' + query(next)} />
    </>
  );
}
