import { Module } from '@nestjs/common';
import { FamiliesController } from './families.controller';
import { FamiliesService } from './families.service';
import { ChildrenController } from './children.controller';
import { ChildrenService } from './children.service';

@Module({
  controllers: [FamiliesController, ChildrenController],
  providers: [FamiliesService, ChildrenService],
  exports: [FamiliesService, ChildrenService],
})
export class FamiliesModule {}
