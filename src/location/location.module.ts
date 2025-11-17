import { Module } from '@nestjs/common';
import { LocationController } from './location.controller';
import { LocationService } from './location.service';
import { GeofencingService } from './services/geofencing.service';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [NotificationsModule],
  controllers: [LocationController],
  providers: [LocationService, GeofencingService],
  exports: [LocationService],
})
export class LocationModule {}
