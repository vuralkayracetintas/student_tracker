'use client';
import { useActionState } from 'react';
import { change, type Change } from '@/app/actions';
import { text } from '@/lib/text';

type Props = {
  id: string;
  kind: Change;
  title: string;
  info: string;
  days?: { min: string; max: string };
};

/** Opens first, so that nothing changes with a single click. */
export function ChangeForm({ id, kind, title, info, days }: Props) {
  const [result, action, pending] = useActionState(change, null);
  return (
    <details className="card" open={result ? true : undefined}>
      <summary>{title}</summary>
      <form action={action} className="stack">
        <input type="hidden" name="id" value={id} />
        <input type="hidden" name="kind" value={kind} />
        <p>{info}</p>
        {days && (
          <label>
            {text.giftUntil}
            <input name="until" type="date" {...days} defaultValue={result?.values?.until} required />
          </label>
        )}
        <label>
          {text.reason}
          <input
            name="reason"
            defaultValue={result?.values?.reason}
            minLength={3}
            maxLength={300}
            autoComplete="off"
            required
          />
          <small>{text.reasonInfo}</small>
        </label>
        <button disabled={pending} className={kind === 'suspend' || kind === 'revoke' ? 'danger' : undefined}>
          {title}
        </button>
        {result && <p role="alert">{result.message}</p>}
      </form>
    </details>
  );
}
