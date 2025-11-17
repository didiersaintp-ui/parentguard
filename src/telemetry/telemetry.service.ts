import { Injectable, Logger } from '@nestjs/common';
import { InjectQueue } from '@nestjs/bull';
import { Queue } from 'bull';
import { PrismaService } from '../common/prisma/prisma.service';
import { TelemetryEventType } from '@prisma/client';

@Injectable()
export class TelemetryService {
  private readonly logger = new Logger(TelemetryService.name);

  constructor(
    private readonly prisma: PrismaService,
    @InjectQueue('telemetry') private telemetryQueue: Queue,
  ) {}

  /**
   * Ingest telemetry event (high-throughput)
   */
  async ingestEvent(eventData: any) {
    // Queue for async processing to handle high throughput
    await this.telemetryQueue.add('process-event', eventData, {
      attempts: 3,
      backoff: {
        type: 'exponential',
        delay: 2000,
      },
    });

    return { message: 'Event queued for processing' };
  }

  /**
   * Process telemetry event
   */
  async processEvent(eventData: any) {
    const {
      deviceId,
      childProfileId,
      eventType,
      appId,
      appName,
      category,
      duration,
      urlHash,
      latitude,
      longitude,
      accuracy,
      eventData: additionalData,
    } = eventData;

    await this.prisma.telemetryEvent.create({
      data: {
        deviceId,
        childProfileId,
        eventType: eventType as TelemetryEventType,
        appId,
        appName,
        category,
        duration,
        urlHash,
        latitude,
        longitude,
        accuracy,
        eventData: additionalData,
      },
    });

    this.logger.debug(`Telemetry event processed: ${eventType} for device ${deviceId}`);
  }

  /**
   * Get usage stats for child
   */
  async getUsageStats(childProfileId: string, startDate: Date, endDate: Date) {
    const stats = await this.prisma.telemetryAggregateDaily.findMany({
      where: {
        childProfileId,
        date: {
          gte: startDate,
          lte: endDate,
        },
      },
      orderBy: { date: 'desc' },
    });

    return stats;
  }

  /**
   * Get app usage breakdown
   */
  async getAppUsage(childProfileId: string, date: Date) {
    const stats = await this.prisma.telemetryAggregateDaily.findMany({
      where: {
        childProfileId,
        date,
        appId: { not: null },
      },
      orderBy: { totalDuration: 'desc' },
    });

    return stats;
  }
}
