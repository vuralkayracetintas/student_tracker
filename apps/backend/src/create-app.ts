import { NestFactory } from '@nestjs/core';
import { ArgumentsHost, Catch, ExceptionFilter, HttpException, Logger } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { isIP } from 'node:net';
import { ServerResponse } from 'node:http';
import { adminKey } from './admin/secret-box';
import { AppModule } from './app.module';

// eslint-disable-next-line @typescript-eslint/no-require-imports
const { json } = require('express') as {
  json: (options: { limit: string }) => (req: unknown, res: ServerResponse, next: () => void) => void;
};

// Never expose request payloads, Prisma errors or authentication secrets.
@Catch()
class ApiErrors implements ExceptionFilter {
  catch(error: unknown, host: ArgumentsHost) {
    const response = host.switchToHttp().getResponse<ServerResponse>();
    const rawStatus =
      error instanceof HttpException
        ? error.getStatus()
        : error && typeof error === 'object' && 'status' in error && typeof error.status === 'number'
          ? error.status
          : 500;
    const status = rawStatus;
    if (status >= 500) {
      const requestId = randomUUID();
      response.setHeader('X-Request-Id', requestId);
      Logger.error({ event: 'request_failed', status, requestId }, 'ApiErrors');
    }
    const details = error instanceof HttpException ? error.getResponse() : null;
    const code =
      details && typeof details === 'object' && 'code' in details
        ? details.code
        : status === 413
          ? 'PAYLOAD_TOO_LARGE'
          : status === 429
            ? 'RATE_LIMITED'
            : 'REQUEST_FAILED';
    const lessonIds =
      details &&
      typeof details === 'object' &&
      'lessonIds' in details &&
      Array.isArray(details.lessonIds) &&
      details.lessonIds.every((item): item is string => typeof item === 'string')
        ? details.lessonIds
        : undefined;
    response.writeHead(status, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' });
    response.end(JSON.stringify(lessonIds ? { code, lessonIds } : { code }));
  }
}

export function trustedProxies(value?: string) {
  if (!value?.trim()) return false;
  const addresses = value.split(',').map((address) => address.trim());
  if (addresses.some((address) => !isIP(address))) {
    throw new Error('DD_TRUSTED_PROXIES must list individual proxy IP addresses');
  }
  return addresses;
}

export async function createApp() {
  const proxies = trustedProxies(process.env.DD_TRUSTED_PROXIES);
  // A malformed key stops the start instead of every administrator login.
  adminKey();
  const app = await NestFactory.create(AppModule, { bodyParser: false });
  app.getHttpAdapter().getInstance().disable('x-powered-by');
  app.getHttpAdapter().getInstance().disable('etag');
  app.getHttpAdapter().getInstance().set('trust proxy', proxies);
  // Group attendance allows up to 100 participants with 2×1000 UTF-8 characters.
  app.use('/api/v1/lessons/:id/attendance', json({ limit: '1mb' }));
  app.use(json({ limit: '128kb' }));
  app.use((_req: unknown, res: ServerResponse, next: () => void) => {
    res.setHeader('Cache-Control', 'no-store');
    next();
  });
  app.useGlobalFilters(new ApiErrors());
  app.setGlobalPrefix('api/v1');
  return app;
}
