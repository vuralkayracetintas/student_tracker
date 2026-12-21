import { ThrottlerException } from '@nestjs/throttler';

// Bound both Argon2 memory use and the time a request can wait for a slot.
export class PasswordWork {
  private active = 0;
  private readonly waiting = new Set<() => void>();

  private async acquire() {
    if (this.active < 4) {
      this.active++;
      return;
    }
    if (this.waiting.size >= 32) throw new ThrottlerException();
    await new Promise<void>((resolve, reject) => {
      const start = () => {
        clearTimeout(timer);
        resolve();
      };
      const timer = setTimeout(() => {
        this.waiting.delete(start);
        reject(new ThrottlerException());
      }, 2000);
      this.waiting.add(start);
    });
  }

  async run<T>(work: () => Promise<T>): Promise<T> {
    await this.acquire();
    try {
      return await work();
    } finally {
      // Transfer the occupied slot directly to the oldest live waiter.
      const next = this.waiting.values().next().value;
      if (next) {
        this.waiting.delete(next);
        next();
      } else {
        this.active--;
      }
    }
  }
}
