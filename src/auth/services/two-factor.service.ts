import { Injectable, BadRequestException, UnauthorizedException, Logger } from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';
import { authenticator } from 'otplib';
import * as QRCode from 'qrcode';

@Injectable()
export class TwoFactorService {
  private readonly logger = new Logger(TwoFactorService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Enable 2FA for user - generate secret and QR code
   */
  async enable2FA(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user) {
      throw new BadRequestException('User not found');
    }

    if (user.twoFactorEnabled) {
      throw new BadRequestException('2FA is already enabled');
    }

    // Generate secret
    const secret = authenticator.generateSecret();

    // Generate OTPAuth URL
    const otpauthUrl = authenticator.keyuri(user.email, 'ParentGuard', secret);

    // Generate QR code
    const qrCode = await QRCode.toDataURL(otpauthUrl);

    // Save secret (not enabled yet, needs verification)
    await this.prisma.user.update({
      where: { id: userId },
      data: { twoFactorSecret: secret },
    });

    this.logger.log(`2FA setup initiated for user: ${userId}`);

    return {
      secret,
      qrCode,
      message: 'Scan the QR code with your authenticator app and verify',
    };
  }

  /**
   * Verify 2FA token and activate
   */
  async verify2FA(userId: string, token: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user || !user.twoFactorSecret) {
      throw new BadRequestException('2FA not set up');
    }

    // Verify token
    const isValid = authenticator.check(token, user.twoFactorSecret);

    if (!isValid) {
      throw new UnauthorizedException('Invalid 2FA token');
    }

    // Enable 2FA
    await this.prisma.user.update({
      where: { id: userId },
      data: { twoFactorEnabled: true },
    });

    this.logger.log(`2FA enabled for user: ${userId}`);
  }

  /**
   * Disable 2FA
   */
  async disable2FA(userId: string, token: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user || !user.twoFactorEnabled || !user.twoFactorSecret) {
      throw new BadRequestException('2FA is not enabled');
    }

    // Verify token before disabling
    const isValid = authenticator.check(token, user.twoFactorSecret);

    if (!isValid) {
      throw new UnauthorizedException('Invalid 2FA token');
    }

    // Disable 2FA
    await this.prisma.user.update({
      where: { id: userId },
      data: {
        twoFactorEnabled: false,
        twoFactorSecret: null,
      },
    });

    this.logger.log(`2FA disabled for user: ${userId}`);
  }
}
