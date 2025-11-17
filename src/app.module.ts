import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { ThrottlerModule } from '@nestjs/throttler';
import { ScheduleModule } from '@nestjs/schedule';
import { BullModule } from '@nestjs/bull';
import { CacheModule } from '@nestjs/cache-manager';
import * as redisStore from 'cache-manager-redis-store';
import { WinstonModule } from 'nest-winston';
import * as winston from 'winston';

// Common
import { PrismaModule } from './common/prisma/prisma.module';
import { ConfigurationModule } from './config/configuration.module';

// Feature Modules
import { AuthModule } from './auth/auth.module';
import { FamiliesModule } from './families/families.module';
import { PoliciesModule } from './policies/policies.module';
import { TelemetryModule } from './telemetry/telemetry.module';
import { RequestsModule } from './requests/requests.module';
import { DnsModule } from './dns/dns.module';
import { BillingModule } from './billing/billing.module';
import { LocationModule } from './location/location.module';
import { TamperModule } from './tamper/tamper.module';
import { DevicesModule } from './devices/devices.module';
import { NotificationsModule } from './notifications/notifications.module';
import { ComplianceModule } from './compliance/compliance.module';
import { KnoxModule } from './knox/knox.module';

@Module({
  imports: [
    // Configuration
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: ['.env.local', '.env'],
    }),

    // Logging
    WinstonModule.forRoot({
      transports: [
        new winston.transports.Console({
          format: winston.format.combine(
            winston.format.timestamp(),
            winston.format.ms(),
            winston.format.colorize(),
            winston.format.printf(({ timestamp, level, message, context }) => {
              return `${timestamp} [${context}] ${level}: ${message}`;
            }),
          ),
        }),
      ],
    }),

    // Rate Limiting
    ThrottlerModule.forRoot([
      {
        ttl: 60000, // 60 seconds
        limit: 100, // 100 requests per minute
      },
    ]),

    // Task Scheduling
    ScheduleModule.forRoot(),

    // Queue (BullMQ with Redis)
    BullModule.forRootAsync({
      useFactory: () => ({
        redis: {
          host: process.env.REDIS_HOST || 'localhost',
          port: parseInt(process.env.REDIS_PORT || '6379'),
          password: process.env.REDIS_PASSWORD,
          db: parseInt(process.env.REDIS_DB || '0'),
        },
      }),
    }),

    // Cache (Redis)
    CacheModule.registerAsync({
      isGlobal: true,
      useFactory: () => ({
        store: redisStore,
        host: process.env.REDIS_HOST || 'localhost',
        port: parseInt(process.env.REDIS_PORT || '6379'),
        password: process.env.REDIS_PASSWORD,
        db: parseInt(process.env.REDIS_DB || '0'),
        ttl: 3600, // 1 hour default
      }),
    }),

    // Common
    PrismaModule,
    ConfigurationModule,

    // Feature Modules
    AuthModule,
    FamiliesModule,
    PoliciesModule,
    TelemetryModule,
    RequestsModule,
    DnsModule,
    BillingModule,
    LocationModule,
    TamperModule,
    DevicesModule,
    NotificationsModule,
    ComplianceModule,
    KnoxModule,
  ],
})
export class AppModule {}
