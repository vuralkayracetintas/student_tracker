'use client';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { text } from '@/lib/text';

const items = [
  ['/', text.overview],
  ['/accounts', text.accounts],
  ['/audit', text.audit],
] as const;

export function Menu() {
  const path = usePathname();
  return (
    <nav aria-label={text.menu}>
      {items.map(([href, label]) => {
        const here = href === '/' ? path === '/' : path.startsWith(href);
        return (
          <Link key={href} href={href} aria-current={here ? 'page' : undefined}>
            {label}
          </Link>
        );
      })}
    </nav>
  );
}
