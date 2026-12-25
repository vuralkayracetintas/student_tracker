import type { Metadata } from 'next';
import Link from 'next/link';
import { notFound } from 'next/navigation';
import { api, ApiError, type AccountDetail } from '@/lib/api';
import { actions, day, isoDay, membershipText, text } from '@/lib/text';
import { Events, Status } from '../../parts';
import { ChangeForm } from './change-form';

export const metadata: Metadata = { title: text.accounts };

async function load(id: string) {
  if (!/^[0-9a-f-]{36}$/.test(id)) notFound();
  try {
    return await api<AccountDetail>('/admin/accounts/' + id);
  } catch (error) {
    if (error instanceof ApiError && [400, 404].includes(error.status)) notFound();
    throw error;
  }
}

export default async function AccountPage({ params, searchParams }: PageProps<'/accounts/[id]'>) {
  const { id } = await params;
  const { done } = await searchParams;
  const { account, events } = await load(id);
  const now = new Date();
  const gift = account.giftEndsAt && new Date(account.giftEndsAt) > now ? account.giftEndsAt : null;
  const limit = new Date(now.getTime() + 365 * 86_400_000);
  return (
    <>
      <p>
        <Link href="/accounts">{text.back}</Link>
      </p>
      <h1 className="address">{account.email}</h1>
      {done && events[0] && (
        <p role="status" className="tag mint">
          {text.done} {actions[events[0].action]}.
        </p>
      )}
      <dl className="card facts">
        <div>
          <dt>{text.status}</dt>
          <dd>
            <Status active={account.active} />
          </dd>
        </div>
        <div>
          <dt>{text.registered}</dt>
          <dd>{day(account.registeredAt)}</dd>
        </div>
        <div>
          <dt>{text.membership}</dt>
          <dd>{membershipText(account.membership)}</dd>
        </div>
        {gift && account.membership?.plan !== 'gift' && (
          <div>
            <dt>{text.giftNow}</dt>
            <dd>{day(gift)}</dd>
          </div>
        )}
      </dl>
      {/* A new record closes and empties the forms. */}
      <div className="changes" key={events[0]?.seq}>
        <ChangeForm
          id={id}
          kind="gift"
          title={gift ? text.giftChange : text.gift}
          info={text.giftInfo}
          days={{ min: isoDay(now), max: isoDay(limit) }}
        />
        {gift && <ChangeForm id={id} kind="revoke" title={text.revoke} info={text.revokeInfo} />}
        {account.active ? (
          <ChangeForm id={id} kind="suspend" title={text.suspend} info={text.suspendInfo} />
        ) : (
          <ChangeForm id={id} kind="restore" title={text.restore} info={text.restoreInfo} />
        )}
      </div>
      <h2>{text.history}</h2>
      {events.length ? <Events items={events} /> : <p className="card">{text.noHistory}</p>}
    </>
  );
}
