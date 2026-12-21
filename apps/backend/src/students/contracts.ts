import { z } from 'zod';

const text = (max: number) => z.string().trim().min(1).max(max).regex(/^[^\p{Cc}]+$/u);
export const studentInput = z.strictObject({
  fullName: text(120),
  subject: text(80),
  grade: text(40).optional(),
  goal: text(300).optional(),
  requestId: z.string().regex(/^[a-f0-9]{32}$/).optional(),
});
export const studentId = z.uuid();
export const studentQuery = z.strictObject({
  q: z.string().trim().max(120).regex(/^[^\p{Cc}]*$/u).optional(),
  page: z.string().regex(/^[1-9][0-9]{0,5}$/).optional(),
});
export const pageSize = 20;
// Keep this mapping in sync with the backfill in 202612210003_dd04_search.
const equivalents: Record<string, string> = { ç: 'c', ğ: 'g', ı: 'i', ö: 'o', ş: 's', ü: 'u' };
export const searchKey = (name: string) =>
  name.normalize('NFC').toLocaleLowerCase('tr')
    .replace(/[çğıöşü]/gu, letter => equivalents[letter])
    .replace(/\s+/gu, ' ');
