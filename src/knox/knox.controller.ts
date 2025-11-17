import { Controller, Post, Get, Body, Param } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { KnoxService } from './knox.service';

@ApiTags('Knox')
@Controller('knox')
export class KnoxController {
  constructor(private readonly knoxService: KnoxService) {}

  @Post('devices/:deviceId/register')
  async registerDevice(@Param('deviceId') deviceId: string, @Body() knoxData: any) {
    return this.knoxService.registerKnoxDevice(deviceId, knoxData);
  }

  @Post('devices/:deviceId/provision')
  async provisionDevice(@Param('deviceId') deviceId: string) {
    return this.knoxService.provisionKnoxDevice(deviceId);
  }

  @Post('devices/:deviceId/policy')
  async applyPolicy(@Param('deviceId') deviceId: string, @Body() policyConfig: any) {
    return this.knoxService.applyKnoxPolicy(deviceId, policyConfig);
  }

  @Get('devices/:deviceId/status')
  async getDeviceStatus(@Param('deviceId') deviceId: string) {
    return this.knoxService.getKnoxDeviceStatus(deviceId);
  }
}
