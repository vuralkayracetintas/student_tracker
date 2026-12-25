import Link from 'next/link';
import type { AuditEvent } from '@/lib/api';
import { actions, day, moment, text } from '@/lib/text';

export function Status({ active }: { active: boolean }) {
  return <span className={active ? 'tag mint' : 'tag pink'}>{active ? text.active : text.suspended}</span>;
}

export function Pager({ page, total, size, href }: { page: number; total: number; size: number; href: (page: number) => string }) {
  const last = Math.max(1, Math.ceil(total / size));
  if (last === 1) return null;
  return (
    <nav className="pager" aria-label={text.pages}>
      {page > 1 && <Link href={href(page - 1)}>{text.previous}</Link>}
      <span>
        {page} / {last}
      </span>
      {page < last && <Link href={href(page + 1)}>{text.next}</Link>}
    </nav>
  );
}

export function Events({ items, withAccount }: { items: AuditEvent[]; withAccount?: boolean }) {
  return (
    <div className="scroll">
      <table>
        <thead>
          <tr>
            <th>{text.when}</th>
            <th>{text.what}</th>
            {withAccount && <th>{text.whom}</th>}
            <th>{text.reason}</th>
            <th>{text.who}</th>
          </tr>
        </thead>
        <tbody>
          {items.map((item) => (
            <tr key={item.seq}>
              <td>{moment(item.createdAt)}</td>
              <td>
                {actions[item.action]}
                {item.endsAt && <small>{day(item.endsAt)}</small>}
              </td>
              {withAccount && (
                <td>{item.user && <Link href={'/accounts/' + item.user.id}>{item.user.email}</Link>}</td>
              )}
              <td className="reason">{item.reason}</td>
              <td>{item.admin}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
