import { Module, Global } from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import { FcmService } from './services/fcm.service';
import { ApnsService } from './services/apns.service';

@Global()
@Module({
  providers: [NotificationsService, FcmService, ApnsService],
  exports: [NotificationsService],
})
export class NotificationsModule {}
