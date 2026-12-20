export function parsePort(value: string | undefined): number {
  if (value === undefined) return 3000;

  const port = Number(value);
  if (!/^[0-9]+$/.test(value) || port < 1 || port > 65535) {
    throw new Error('PORT 1 ile 65535 arasında bir tam sayı olmalıdır.');
  }
  return port;
}
