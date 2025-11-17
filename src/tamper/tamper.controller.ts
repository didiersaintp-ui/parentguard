import { Controller, Get, Post, Patch, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { TamperService } from './tamper.service';

@ApiTags('Tamper')
@Controller('tamper')
export class TamperController {
  constructor(private readonly tamperService: TamperService) {}

  @Post('report')
  async reportIncident(@Body() incidentData: any) {
    return this.tamperService.reportIncident(incidentData.deviceId, incidentData);
  }

  @Get('devices/:deviceId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async getIncidents(@Param('deviceId') deviceId: string) {
    return this.tamperService.getIncidents(deviceId);
  }

  @Patch('incidents/:incidentId/resolve')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async resolveIncident(
    @Param('incidentId') incidentId: string,
    @CurrentUser('userId') userId: string,
    @Body('notes') notes?: string,
  ) {
    return this.tamperService.resolveIncident(incidentId, userId, notes);
  }
}
