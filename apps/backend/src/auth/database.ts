import { CanActivate, Injectable, OnApplicationShutdown, ServiceUnavailableException } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';

@Injectable()
export class DatabaseConfigured implements CanActivate {
  canActivate() {
    if (!process.env.DATABASE_URL) {
      throw new ServiceUnavailableException({ code: 'DATABASE_UNAVAILABLE' });
    }
    return true;
  }
}

@Injectable()
export class Database extends PrismaClient implements OnApplicationShutdown {
  constructor() {
    // Keep the health probe independent from DB availability.
    const connectionString = process.env.DATABASE_URL;
    super({ adapter: new PrismaPg({ connectionString, connectionTimeoutMillis: 5000 }) });
  }

  async onApplicationShutdown() {
    await this.$disconnect();
  }
}
