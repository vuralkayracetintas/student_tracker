import { Logger } from '@nestjs/common';
import { createApp } from './create-app';
import { parsePort } from './port';

async function bootstrap() {
  const port = parsePort(process.env.PORT);
  const app = await createApp();
  app.enableShutdownHooks(['SIGINT', 'SIGTERM']);
  await app.listen(port, '127.0.0.1');
  Logger.log(await app.getUrl(), 'Bootstrap');
}

bootstrap().catch((error: unknown) => {
  Logger.error(error instanceof Error ? error.message : String(error), 'Bootstrap');
  process.exitCode = 1;
});
