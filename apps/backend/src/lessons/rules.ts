import { ConflictException } from '@nestjs/common';
import { Availability, Lesson } from '@prisma/client';
import { Slot } from './contracts';

export function conflict(code = 'LESSON_CONFLICT', extra?: { lessonIds?: string[] }): never {
  throw new ConflictException(extra?.lessonIds?.length ? { code, lessonIds: extra.lessonIds } : { code });
}

export function elapsed(lesson: Pick<Lesson, 'runningSince'> & { elapsedMs: bigint | number }, now: Date) {
  const delta = lesson.runningSince ? Math.max(0, +now - +lesson.runningSince) : 0;
  return Number(lesson.elapsedMs) + delta;
}

export function effect(lesson: Pick<Lesson, 'pricing' | 'rate'>, seconds: number, billable: boolean) {
  const rate = billable ? BigInt(lesson.rate) : 0n;
  // Rates and amounts are in kuruş. Round only once, half up.
  const amount = lesson.pricing === 'hourly' ? (rate * BigInt(seconds) + 1800n) / 3600n : rate;
  return { amount, credits: billable && lesson.pricing === 'package' ? 1 : 0 };
}

// Encode local wall-clock fields on a UTC axis for calendar arithmetic.
function wall(instant: Date, zone: string) {
  const formatter = new Intl.DateTimeFormat('sv-SE', {
    timeZone: zone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
    hourCycle: 'h23',
  });
  const parts = Object.fromEntries(formatter.formatToParts(instant).map((p) => [p.type, p.value]));
  return Date.UTC(
    +parts.year,
    +parts.month - 1,
    +parts.day,
    +parts.hour,
    +parts.minute,
    +parts.second,
    instant.getUTCMilliseconds(),
  );
}

export function shift(instant: Date, zone: string, delta: number) {
  if (!delta) return instant;
  const target = wall(instant, zone) + delta;
  let guess = new Date(+instant + delta);
  for (let i = 0; i < 3; i++) {
    const diff = target - wall(guess, zone);
    if (!diff) return guess;
    guess = new Date(+guess + diff);
  }
  return conflict('UNAVAILABLE'); // nonexistent local time
}

export function slot(input: Slot, offset = 0) {
  const { zone, online, location } = input;
  const startsAt = shift(new Date(input.startsAt), zone, offset);
  return { zone, online, location, startsAt, endsAt: new Date(+startsAt + input.minutes * 60000) };
}

/** Calendar date of an instant in the given zone, as YYYY-MM-DD. */
export function localDay(instant: Date, zone: string) {
  return new Date(wall(instant, zone)).toISOString().slice(0, 10);
}

/** The first instant of a calendar date, given as YYYY-MM-DD, in the zone. */
export function dayStart(day: string, zone: string) {
  const target = Date.parse(day);
  const guess = new Date(2 * target - wall(new Date(target), zone));
  // The offset can differ around a clock change, which can also skip midnight.
  const start = new Date(+guess + target - wall(guess, zone));
  return wall(start, zone) < target ? guess : start;
}

export function localDiff(a: Date, b: Date, zone: string) {
  return wall(a, zone) - wall(b, zone);
}

export function checkHours(hours: Availability | null, start: Date, end: Date) {
  if (!hours) return;
  const date = new Date(wall(start, hours.zone));
  const day = date.toISOString().slice(0, 10);
  const midnight = date.setUTCHours(0, 0, 0, 0);
  if (
    !hours.weekdays.includes(date.getUTCDay() || 7) ||
    hours.holidays.includes(day) ||
    wall(start, hours.zone) < midnight + hours.start * 60000 ||
    wall(end, hours.zone) > midnight + hours.end * 60000
  )
    conflict('UNAVAILABLE');
}
