import { Module } from '@nestjs/common';
import { PoliciesController } from './policies.controller';
import { PoliciesService } from './policies.service';
import { PolicySyncService } from './services/policy-sync.service';

@Module({
  controllers: [PoliciesController],
  providers: [PoliciesService, PolicySyncService],
  exports: [PoliciesService],
})
export class PoliciesModule {}
