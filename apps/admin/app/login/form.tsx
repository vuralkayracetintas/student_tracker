'use client';
import { useActionState } from 'react';
import { text } from '@/lib/text';
import { login } from '../actions';

export function LoginForm() {
  const [result, action, pending] = useActionState(login, null);
  return (
    <form action={action} className="card stack">
      <label>
        {text.email}
        <input
          name="email"
          type="email"
          autoComplete="username"
          defaultValue={result?.values?.email}
          required
          maxLength={254}
        />
      </label>
      <label>
        {text.password}
        <input name="password" type="password" autoComplete="current-password" required minLength={12} maxLength={128} />
      </label>
      <label>
        {text.code}
        <input
          name="code"
          inputMode="numeric"
          autoComplete="one-time-code"
          pattern="[0-9]{3}\s?[0-9]{3}"
          title={text.codeInfo}
          required
        />
        <small>{text.codeInfo}</small>
      </label>
      {result && <p role="alert">{result.message}</p>}
      <button disabled={pending}>{text.login}</button>
    </form>
  );
}
