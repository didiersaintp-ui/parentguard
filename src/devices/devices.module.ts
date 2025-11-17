import { Module } from '@nestjs/common';
import { DevicesController } from './devices.controller';
import { DevicesService } from './devices.service';
import { DevicePairingService } from './services/pairing.service';

@Module({
  controllers: [DevicesController],
  providers: [DevicesService, DevicePairingService],
  exports: [DevicesService],
})
export class DevicesModule {}
