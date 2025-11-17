import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { PrismaService } from '../../common/prisma/prisma.service';

@Injectable()
export class TelemetryAggregationService {
  private readonly logger = new Logger(TelemetryAggregationService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Aggregate daily telemetry (runs hourly)
   */
  @Cron(CronExpression.EVERY_HOUR)
  async aggregateDaily() {
    this.logger.log('Starting daily telemetry aggregation');

    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    yesterday.setHours(0, 0, 0, 0);

    // In production, use TimescaleDB continuous aggregates
    // This is a simplified version using raw queries

    await this.prisma.$executeRaw`
      INSERT INTO telemetry_aggregate_daily (date, device_id, child_profile_id, app_id, category, total_duration, session_count, created_at)
      SELECT
        DATE(timestamp) as date,
        device_id,
        child_profile_id,
        app_id,
        category,
        SUM(duration) as total_duration,
        COUNT(*) as session_count,
        NOW() as created_at
      FROM telemetry_events
      WHERE DATE(timestamp) = ${yesterday}
      AND event_type = 'APP_USAGE'
      GROUP BY DATE(timestamp), device_id, child_profile_id, app_id, category
      ON CONFLICT (date, device_id, app_id, category)
      DO UPDATE SET
        total_duration = EXCLUDED.total_duration,
        session_count = EXCLUDED.session_count
    `;

    this.logger.log('Daily aggregation completed');
  }

  /**
   * Aggregate weekly telemetry (runs daily)
   */
  @Cron(CronExpression.EVERY_DAY_AT_2AM)
  async aggregateWeekly() {
    this.logger.log('Starting weekly telemetry aggregation');

    const lastWeek = new Date();
    lastWeek.setDate(lastWeek.getDate() - 7);

    await this.prisma.$executeRaw`
      INSERT INTO telemetry_aggregate_weekly (week_start, device_id, child_profile_id, app_id, category, total_duration, session_count, created_at)
      SELECT
        DATE_TRUNC('week', date) as week_start,
        device_id,
        child_profile_id,
        app_id,
        category,
        SUM(total_duration) as total_duration,
        SUM(session_count) as session_count,
        NOW() as created_at
      FROM telemetry_aggregate_daily
      WHERE date >= ${lastWeek}
      GROUP BY DATE_TRUNC('week', date), device_id, child_profile_id, app_id, category
      ON CONFLICT (week_start, device_id, app_id, category)
      DO UPDATE SET
        total_duration = EXCLUDED.total_duration,
        session_count = EXCLUDED.session_count
    `;

    this.logger.log('Weekly aggregation completed');
  }

  /**
   * Clean up old telemetry data
   */
  @Cron(CronExpression.EVERY_DAY_AT_3AM)
  async cleanupOldData() {
    const retentionDays = 90;
    const cutoffDate = new Date();
    cutoffDate.setDate(cutoffDate.getDate() - retentionDays);

    const result = await this.prisma.telemetryEvent.deleteMany({
      where: {
        timestamp: {
          lt: cutoffDate,
        },
      },
    });

    this.logger.log(`Cleaned up ${result.count} old telemetry events`);
  }
}
