import Link from 'next/link';
import { text } from '@/lib/text';

export default function Missing() {
  return (
    <main className="alone">
      <h1>{text.missingTitle}</h1>
      <p>{text.missing}</p>
      <Link href="/">{text.home}</Link>
    </main>
  );
}
