import { Controller, Get, Post, Body, Param, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { LocationService } from './location.service';

@ApiTags('Location')
@Controller('location')
export class LocationController {
  constructor(private readonly locationService: LocationService) {}

  @Post('update')
  async updateLocation(@Body() body: any) {
    return this.locationService.recordLocation(
      body.deviceId,
      body.childProfileId,
      body.location,
    );
  }

  @Post('sos')
  async createSosAlert(@Body() body: any) {
    return this.locationService.createSosAlert(
      body.childProfileId,
      body.deviceId,
      body.location,
    );
  }

  @Get('children/:childId/current')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async getCurrentLocation(@Param('childId') childId: string) {
    return this.locationService.getCurrentLocation(childId);
  }

  @Get('children/:childId/history')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async getLocationHistory(
    @Param('childId') childId: string,
    @Query('startDate') startDate: string,
    @Query('endDate') endDate: string,
  ) {
    return this.locationService.getLocationHistory(
      childId,
      new Date(startDate),
      new Date(endDate),
    );
  }
}
