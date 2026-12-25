import Link from 'next/link';
import { api, type Overview } from '@/lib/api';
import { plans, text } from '@/lib/text';

function Numbers({ items, tone }: { items: [string, number, string?][]; tone: string }) {
  return (
    <dl className={'numbers ' + tone}>
      {items.map(([label, value, href]) => (
        <div key={label}>
          <dt>{href ? <Link href={href}>{label}</Link> : label}</dt>
          <dd>{value.toLocaleString('tr-TR')}</dd>
        </div>
      ))}
    </dl>
  );
}

export default async function OverviewPage() {
  const o = await api<Overview>('/admin/overview');
  return (
    <>
      <h1>{text.overview}</h1>
      <Numbers
        tone="lavender"
        items={[
          [text.teachers, o.teachers, '/accounts'],
          [text.recent, o.recent],
          [text.suspendedCount, o.suspended, '/accounts?status=suspended'],
        ]}
      />
      <h2>{text.plusTitle}</h2>
      <p className="muted">{text.plusInfo}</p>
      <Numbers
        tone="sun"
        items={[
          [plans.monthly, o.monthly],
          [plans.yearly, o.yearly],
          [text.gifted, o.gift],
        ]}
      />
      <h2>{text.linkedTitle}</h2>
      <p className="muted">{text.linkedInfo}</p>
      <Numbers
        tone="mint"
        items={[
          [text.students, o.students],
          [text.guardians, o.guardians],
        ]}
      />
    </>
  );
}
