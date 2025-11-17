import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { NotificationType, NotificationChannel, NotificationStatus } from '@prisma/client';
import { FcmService } from './services/fcm.service';
import { ApnsService } from './services/apns.service';

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly fcmService: FcmService,
    private readonly apnsService: ApnsService,
  ) {}

  /**
   * Notify all parents in family
   */
  async notifyParents(familyId: string, notification: any) {
    const members = await this.prisma.familyMember.findMany({
      where: {
        familyId,
        role: { in: ['OWNER', 'PARENT'] },
        leftAt: null,
      },
      include: { user: true },
    });

    for (const member of members) {
      await this.sendNotification(member.userId, notification);
    }
  }

  /**
   * Notify child's device
   */
  async notifyChild(childProfileId: string, notification: any) {
    const devices = await this.prisma.device.findMany({
      where: {
        childProfileId,
        status: 'ACTIVE',
      },
    });

    // Get device tokens
    const tokens = await this.prisma.deviceToken.findMany({
      where: {
        userId: childProfileId, // Assuming child has user account
        isActive: true,
      },
    });

    for (const token of tokens) {
      if (token.platform === 'ANDROID') {
        await this.fcmService.send(token.token, notification);
      } else if (token.platform === 'IOS') {
        await this.apnsService.send(token.token, notification);
      }
    }
  }

  /**
   * Send notification to user
   */
  async sendNotification(userId: string, notificationData: any) {
    const notification = await this.prisma.notification.create({
      data: {
        recipientId: userId,
        type: notificationData.type as NotificationType,
        channel: NotificationChannel.PUSH,
        title: notificationData.title,
        body: notificationData.body,
        data: notificationData.data || {},
      },
    });

    // Get user's device tokens
    const tokens = await this.prisma.deviceToken.findMany({
      where: {
        userId,
        isActive: true,
      },
    });

    for (const token of tokens) {
      try {
        let messageId: string | undefined;

        if (token.platform === 'ANDROID') {
          messageId = await this.fcmService.send(token.token, notificationData);
        } else if (token.platform === 'IOS') {
          messageId = await this.apnsService.send(token.token, notificationData);
        }

        await this.prisma.notification.update({
          where: { id: notification.id },
          data: {
            status: NotificationStatus.SENT,
            sentAt: new Date(),
            fcmMessageId: messageId,
          },
        });

        await this.prisma.deviceToken.update({
          where: { id: token.id },
          data: { lastUsedAt: new Date() },
        });
      } catch (error) {
        this.logger.error(`Failed to send notification: ${error.message}`);

        await this.prisma.notification.update({
          where: { id: notification.id },
          data: {
            status: NotificationStatus.FAILED,
            errorMessage: error.message,
            retryCount: { increment: 1 },
          },
        });
      }
    }

    return notification;
  }

  /**
   * Register device token
   */
  async registerDeviceToken(userId: string, token: string, platform: string) {
    return this.prisma.deviceToken.upsert({
      where: { token },
      create: {
        userId,
        token,
        platform: platform as any,
      },
      update: {
        isActive: true,
        lastUsedAt: new Date(),
      },
    });
  }
}
