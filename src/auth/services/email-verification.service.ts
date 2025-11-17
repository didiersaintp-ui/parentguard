import { Injectable, BadRequestException, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../../common/prisma/prisma.service';
import { randomBytes } from 'crypto';

@Injectable()
export class EmailVerificationService {
  private readonly logger = new Logger(EmailVerificationService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
  ) {}

  /**
   * Send email verification token
   */
  async sendVerificationEmail(userId: string, email: string) {
    // Generate verification token
    const token = randomBytes(32).toString('hex');
    const expiresAt = new Date();
    expiresAt.setSeconds(
      expiresAt.getSeconds() +
        this.configService.get('security.emailVerificationExpiry', 86400),
    );

    // Save token
    await this.prisma.user.update({
      where: { id: userId },
      data: {
        emailVerificationToken: token,
        emailVerificationExpiry: expiresAt,
      },
    });

    // TODO: Send email using email service
    const verificationUrl = `${this.configService.get('app.frontendUrl')}/verify-email?token=${token}`;

    this.logger.log(`Verification email sent to: ${email}`);
    this.logger.debug(`Verification URL: ${verificationUrl}`);

    // In production, integrate with SendGrid or similar service
    // await this.emailService.send({
    //   to: email,
    //   subject: 'Verify Your Email',
    //   html: `Click here to verify: ${verificationUrl}`,
    // });
  }

  /**
   * Verify email with token
   */
  async verifyEmail(token: string) {
    const user = await this.prisma.user.findFirst({
      where: {
        emailVerificationToken: token,
        emailVerificationExpiry: {
          gt: new Date(),
        },
      },
    });

    if (!user) {
      throw new BadRequestException('Invalid or expired verification token');
    }

    // Mark email as verified
    await this.prisma.user.update({
      where: { id: user.id },
      data: {
        emailVerified: true,
        emailVerificationToken: null,
        emailVerificationExpiry: null,
      },
    });

    this.logger.log(`Email verified for user: ${user.id}`);

    return {
      message: 'Email verified successfully',
    };
  }

  /**
   * Resend verification email
   */
  async resendVerification(email: string) {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });

    if (!user) {
      // Don't reveal if email exists
      return;
    }

    if (user.emailVerified) {
      throw new BadRequestException('Email already verified');
    }

    await this.sendVerificationEmail(user.id, user.email);
  }
}
