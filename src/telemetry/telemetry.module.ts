import { Module } from '@nestjs/common';
import { BullModule } from '@nestjs/bull';
import { TelemetryController } from './telemetry.controller';
import { TelemetryService } from './telemetry.service';
import { TelemetryAggregationService } from './services/aggregation.service';
import { TelemetryProcessor } from './processors/telemetry.processor';

@Module({
  imports: [
    BullModule.registerQueue({
      name: 'telemetry',
    }),
  ],
  controllers: [TelemetryController],
  providers: [TelemetryService, TelemetryAggregationService, TelemetryProcessor],
  exports: [TelemetryService],
})
export class TelemetryModule {}
