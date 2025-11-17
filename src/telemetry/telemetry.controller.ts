import { Controller, Post, Get, Body, Query, UseGuards, Param } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { TelemetryService } from './telemetry.service';

@ApiTags('Telemetry')
@Controller('telemetry')
export class TelemetryController {
  constructor(private readonly telemetryService: TelemetryService) {}

  @Post('events')
  async ingestEvent(@Body() eventData: any) {
    // Device API - no JWT required, uses device token
    return this.telemetryService.ingestEvent(eventData);
  }

  @Get('children/:childId/usage')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async getUsageStats(
    @Param('childId') childId: string,
    @Query('startDate') startDate: string,
    @Query('endDate') endDate: string,
  ) {
    return this.telemetryService.getUsageStats(
      childId,
      new Date(startDate),
      new Date(endDate),
    );
  }

  @Get('children/:childId/apps')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async getAppUsage(@Param('childId') childId: string, @Query('date') date: string) {
    return this.telemetryService.getAppUsage(childId, new Date(date));
  }
}
