import { Module } from '@nestjs/common';
import { TamperController } from './tamper.controller';
import { TamperService } from './tamper.service';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [NotificationsModule],
  controllers: [TamperController],
  providers: [TamperService],
  exports: [TamperService],
})
export class TamperModule {}
