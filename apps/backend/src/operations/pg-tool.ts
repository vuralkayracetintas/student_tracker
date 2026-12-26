import { spawn } from 'node:child_process';
import { once } from 'node:events';

/**
 * Starts pg_dump or pg_restore for a database. The password goes through the
 * environment, never the argument list. DD_PG_CONTAINER runs the tool inside
 * that Docker container, which must host the same database.
 */
export function pgTool(name: 'pg_dump' | 'pg_restore', url: string, args: string[]) {
  const target = new URL(url);
  const container = process.env.DD_PG_CONTAINER;
  const sslmode = target.searchParams.get('sslmode');
  const connection: Record<string, string> = {
    PGUSER: decodeURIComponent(target.username),
    PGPASSWORD: decodeURIComponent(target.password),
    PGDATABASE: databaseName(url),
    ...(!container && {
      PGHOST: target.hostname,
      PGPORT: target.port || '5432',
      ...(sslmode && { PGSSLMODE: sslmode }),
    }),
  };
  const [command, prefix] = container
    ? ['docker', ['exec', '-i', ...Object.keys(connection).flatMap((key) => ['-e', key]), container, name]]
    : [name, []];
  const child = spawn(command, [...prefix, ...args], { env: { ...process.env, ...connection } });
  // A tool that ends early closes the pipe. Its exit code tells the reason.
  child.stdin.on('error', () => undefined);
  let log = '';
  child.stderr.setEncoding('utf8').on('data', (text: string) => {
    log = (log + text).slice(-20_000);
  });
  const done = once(child, 'close').then(
    ([code]) => {
      if (code === 0) return;
      // The other lines may quote a record.
      const reasons = log.split('\n').filter((line) => /^(pg_\w+: error|Error)/.test(line));
      throw new Error([`${name} tamamlanmadı.`, ...reasons].join('\n'));
    },
    () => {
      throw new Error(`${command} çalıştırılamadı. Kurulu olduğunu kontrol et.`);
    },
  );
  // The caller awaits it later, after the data has passed.
  done.catch(() => undefined);
  return { stdin: child.stdin, stdout: child.stdout, done };
}

export function databaseName(url: string) {
  const name = decodeURIComponent(new URL(url).pathname.slice(1));
  if (!/^\w[\w-]*$/.test(name)) throw new Error('Veritabanı adı yalnız harf, rakam, - ve _ içerebilir.');
  return name;
}
