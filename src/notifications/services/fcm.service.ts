import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as admin from 'firebase-admin';

@Injectable()
export class FcmService {
  private readonly logger = new Logger(FcmService.name);

  constructor(private readonly configService: ConfigService) {
    const projectId = this.configService.get('firebase.projectId');
    const privateKey = this.configService.get('firebase.privateKey');
    const clientEmail = this.configService.get('firebase.clientEmail');

    if (projectId && privateKey && clientEmail) {
      admin.initializeApp({
        credential: admin.credential.cert({
          projectId,
          privateKey: privateKey.replace(/\\n/g, '\n'),
          clientEmail,
        }),
      });
    }
  }

  /**
   * Send FCM push notification
   */
  async send(token: string, notification: any): Promise<string> {
    try {
      const message = {
        notification: {
          title: notification.title,
          body: notification.body,
        },
        data: notification.data || {},
        token,
      };

      const response = await admin.messaging().send(message);
      this.logger.log(`FCM notification sent: ${response}`);

      return response;
    } catch (error) {
      this.logger.error(`FCM send failed: ${error.message}`);
      throw error;
    }
  }
}
