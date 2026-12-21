import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { access, constants, lstat, writeFile } from 'node:fs/promises';
import { isAbsolute, join } from 'node:path';
import { Purpose } from '@prisma/client';

export abstract class Mailbox {
  abstract checkAvailability(): Promise<void>;
  abstract deliver(email: string, purpose: Purpose, code: string, signal: AbortSignal): Promise<void>;
}

// Explicitly enabled, private test mailbox outside the repository. No HTTP reader.
@Injectable()
export class LocalMailbox implements Mailbox {
  async checkAvailability() {
    const dir = process.env.DD_MAIL_DIR;
    const unavailable = new ServiceUnavailableException({ code: 'MAIL_UNAVAILABLE' });
    if (!dir || !isAbsolute(dir) || !['development', 'test'].includes(process.env.NODE_ENV ?? '')) {
      throw unavailable;
    }
    const info = await lstat(dir).catch(() => null);
    if (!info?.isDirectory() || (info.mode & 0o077) !== 0) throw unavailable;
    await access(dir, constants.W_OK).catch(() => {
      throw unavailable;
    });
  }

  async deliver(email: string, purpose: Purpose, code: string, signal: AbortSignal) {
    await this.checkAvailability();
    await writeFile(
      join(process.env.DD_MAIL_DIR!, randomUUID() + '.json'),
      JSON.stringify({ email, purpose, code }),
      { mode: 0o600, flag: 'wx', signal },
    );
  }
}
