import { NestFactory } from '@nestjs/core';
import { ArgumentsHost, Catch, ExceptionFilter, HttpException, Logger } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { isIP } from 'node:net';
import { ServerResponse } from 'node:http';
import { AppModule } from './app.module';

// Never expose request payloads, Prisma errors or authentication secrets.
@Catch()
class ApiErrors implements ExceptionFilter {
  catch(error: unknown, host: ArgumentsHost) {
    const response = host.switchToHttp().getResponse<ServerResponse>();
    const status = error instanceof HttpException ? error.getStatus() : 500;
    if (status >= 500) {
      const requestId = randomUUID();
      response.setHeader('X-Request-Id', requestId);
      Logger.error({ event: 'request_failed', status, requestId }, 'ApiErrors');
    }
    const details = error instanceof HttpException ? error.getResponse() : null;
    const code =
      details && typeof details === 'object' && 'code' in details
        ? details.code
        : status === 429
          ? 'RATE_LIMITED'
          : 'REQUEST_FAILED';
    response.writeHead(status, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' });
    response.end(JSON.stringify({ code }));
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
  const app = await NestFactory.create(AppModule);
  app.getHttpAdapter().getInstance().disable('x-powered-by');
  app.getHttpAdapter().getInstance().disable('etag');
  app.getHttpAdapter().getInstance().set('trust proxy', proxies);
  app.use((_req: unknown, res: ServerResponse, next: () => void) => {
    res.setHeader('Cache-Control', 'no-store');
    next();
  });
  app.useGlobalFilters(new ApiErrors());
  app.setGlobalPrefix('api/v1');
  return app;
}
