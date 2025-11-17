import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { DeviceStatus, DevicePlatform } from '@prisma/client';

@Injectable()
export class DevicesService {
  private readonly logger = new Logger(DevicesService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Register device
   */
  async registerDevice(childProfileId: string, deviceData: any) {
    const device = await this.prisma.device.create({
      data: {
        childProfileId,
        deviceId: deviceData.deviceId,
        platform: deviceData.platform as DevicePlatform,
        osVersion: deviceData.osVersion,
        appVersion: deviceData.appVersion,
        deviceModel: deviceData.deviceModel,
        deviceName: deviceData.deviceName,
        status: DeviceStatus.UNPAIRED,
      },
    });

    this.logger.log(`Device registered: ${device.id}`);

    return device;
  }

  /**
   * Update device status
   */
  async updateDeviceStatus(deviceId: string, status: DeviceStatus) {
    return this.prisma.device.update({
      where: { id: deviceId },
      data: {
        status,
        ...(status === DeviceStatus.ACTIVE && { lastOnlineAt: new Date() }),
      },
    });
  }

  /**
   * Get devices for child
   */
  async getDevices(childProfileId: string) {
    return this.prisma.device.findMany({
      where: {
        childProfileId,
        deletedAt: null,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  /**
   * Update device heartbeat
   */
  async updateHeartbeat(deviceId: string) {
    await this.prisma.device.update({
      where: { id: deviceId },
      data: {
        lastOnlineAt: new Date(),
        lastSyncAt: new Date(),
      },
    });
  }

  /**
   * Mark device as rooted/jailbroken
   */
  async markCompromised(deviceId: string, isRooted: boolean, isJailbroken: boolean) {
    await this.prisma.device.update({
      where: { id: deviceId },
      data: {
        isRooted,
        isJailbroken,
        status: DeviceStatus.TAMPERED,
      },
    });

    this.logger.warn(`Device marked as compromised: ${deviceId}`);
  }
}
