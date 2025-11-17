import { Module } from '@nestjs/common';
import { KnoxController } from './knox.controller';
import { KnoxService } from './knox.service';

@Module({
  controllers: [KnoxController],
  providers: [KnoxService],
  exports: [KnoxService],
})
export class KnoxModule {}
