import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';
import { DeviceStatus } from '@prisma/client';
import { nanoid } from 'nanoid';
import * as QRCode from 'qrcode';

@Injectable()
export class DevicePairingService {
  private readonly logger = new Logger(DevicePairingService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Generate pairing token and QR code
   */
  async generatePairingToken(childProfileId: string) {
    const token = nanoid(32);

    // Store token temporarily (expires in 15 minutes)
    const expiresAt = new Date();
    expiresAt.setMinutes(expiresAt.getMinutes() + 15);

    // In production, store in Redis for quick lookup
    const pairingData = {
      token,
      childProfileId,
      expiresAt: expiresAt.toISOString(),
    };

    const qrCode = await QRCode.toDataURL(JSON.stringify(pairingData));

    this.logger.log(`Pairing token generated for child: ${childProfileId}`);

    return {
      token,
      qrCode,
      expiresAt,
    };
  }

  /**
   * Pair device using token
   */
  async pairDevice(token: string, deviceId: string) {
    // In production, retrieve from Redis
    // For now, find device with matching token

    const device = await this.prisma.device.findFirst({
      where: {
        pairingToken: token,
        status: DeviceStatus.UNPAIRED,
      },
    });

    if (!device) {
      throw new Error('Invalid pairing token');
    }

    await this.prisma.device.update({
      where: { id: device.id },
      data: {
        status: DeviceStatus.PAIRED,
        pairedAt: new Date(),
        pairingToken: null,
      },
    });

    this.logger.log(`Device paired: ${device.id}`);

    return device;
  }
}
