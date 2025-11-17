import { Module } from '@nestjs/common';
import { ComplianceController } from './compliance.controller';
import { ComplianceService } from './compliance.service';
import { GdprService } from './services/gdpr.service';
import { CoppaService } from './services/coppa.service';

@Module({
  controllers: [ComplianceController],
  providers: [ComplianceService, GdprService, CoppaService],
  exports: [ComplianceService],
})
export class ComplianceModule {}
