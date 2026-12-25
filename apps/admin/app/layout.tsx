import type { Metadata, Viewport } from 'next';
import localFont from 'next/font/local';
import { connection } from 'next/server';
import { text } from '@/lib/text';
import './globals.css';

const body = localFont({ src: './fonts/DMSans.ttf', variable: '--body', weight: '100 1000' });
const display = localFont({ src: './fonts/Fraunces.ttf', variable: '--display', weight: '100 900' });

export const metadata: Metadata = {
  title: { default: `${text.panel} · ${text.brand}`, template: `%s · ${text.brand}` },
  robots: { index: false, follow: false },
};
export const viewport: Viewport = { colorScheme: 'light dark' };

export default async function RootLayout({ children }: LayoutProps<'/'>) {
  // The script policy needs a new nonce for each answer, so nothing is static.
  await connection();
  return (
    <html lang="tr" className={`${body.variable} ${display.variable}`}>
      <body>{children}</body>
    </html>
  );
}
