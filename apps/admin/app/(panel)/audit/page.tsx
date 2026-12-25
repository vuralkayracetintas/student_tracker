import type { Metadata } from 'next';
import { api, type AuditEvent, type Page } from '@/lib/api';
import { pageOf } from '@/lib/query';
import { text } from '@/lib/text';
import { Events, Pager } from '../parts';

export const metadata: Metadata = { title: text.audit };

export default async function AuditPage({ searchParams }: PageProps<'/audit'>) {
  const { items, total, page, pageSize } = await api<Page<AuditEvent>>(
    '/admin/audit?page=' + pageOf((await searchParams).page),
  );
  return (
    <>
      <h1>{text.audit}</h1>
      <p className="muted">{text.auditInfo}</p>
      {items.length ? <Events items={items} withAccount /> : <p className="card">{text.noAudit}</p>}
      <Pager page={page} total={total} size={pageSize} href={(next) => '/audit?page=' + next} />
    </>
  );
}
