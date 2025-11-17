import { Process, Processor } from '@nestjs/bull';
import { Logger } from '@nestjs/common';
import { Job } from 'bull';
import { TelemetryService } from '../telemetry.service';

@Processor('telemetry')
export class TelemetryProcessor {
  private readonly logger = new Logger(TelemetryProcessor.name);

  constructor(private readonly telemetryService: TelemetryService) {}

  @Process('process-event')
  async handleTelemetryEvent(job: Job) {
    this.logger.debug(`Processing telemetry job ${job.id}`);

    try {
      await this.telemetryService.processEvent(job.data);
      return { success: true };
    } catch (error) {
      this.logger.error(`Failed to process telemetry: ${error.message}`, error.stack);
      throw error;
    }
  }
}
