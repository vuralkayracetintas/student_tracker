'use client';
import { text } from '@/lib/text';

export default function Failure({ reset }: { error: Error; reset: () => void }) {
  return (
    <main className="alone">
      <h1>{text.failedTitle}</h1>
      <p>{text.failed}</p>
      <button onClick={reset}>{text.retry}</button>
    </main>
  );
}
