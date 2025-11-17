import { Controller, Get, Post, Patch, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { DevicesService } from './devices.service';
import { DevicePairingService } from './services/pairing.service';

@ApiTags('Devices')
@Controller('devices')
export class DevicesController {
  constructor(
    private readonly devicesService: DevicesService,
    private readonly pairingService: DevicePairingService,
  ) {}

  @Post('register')
  async registerDevice(@Body() deviceData: any) {
    return this.devicesService.registerDevice(deviceData.childProfileId, deviceData);
  }

  @Post('children/:childId/pairing-token')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async generatePairingToken(@Param('childId') childId: string) {
    return this.pairingService.generatePairingToken(childId);
  }

  @Post('pair')
  async pairDevice(@Body() body: { token: string; deviceId: string }) {
    return this.pairingService.pairDevice(body.token, body.deviceId);
  }

  @Get('children/:childId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async getDevices(@Param('childId') childId: string) {
    return this.devicesService.getDevices(childId);
  }

  @Patch(':deviceId/heartbeat')
  async updateHeartbeat(@Param('deviceId') deviceId: string) {
    await this.devicesService.updateHeartbeat(deviceId);
    return { message: 'Heartbeat updated' };
  }
}
