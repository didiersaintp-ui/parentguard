import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { PoliciesService } from './policies.service';

@ApiTags('Policies')
@Controller('families/:familyId/policies')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth('JWT-auth')
export class PoliciesController {
  constructor(private readonly policiesService: PoliciesService) {}

  @Post()
  async createPolicy(
    @Param('familyId') familyId: string,
    @CurrentUser('userId') userId: string,
    @Body() createPolicyDto: any,
  ) {
    return this.policiesService.createPolicy(familyId, userId, createPolicyDto);
  }

  @Get()
  async getPolicies(
    @Param('familyId') familyId: string,
    @Query('childId') childId?: string,
  ) {
    return this.policiesService.getPolicies(familyId, childId);
  }

  @Get(':policyId')
  async getPolicy(@Param('policyId') policyId: string) {
    return this.policiesService.getPolicy(policyId);
  }

  @Patch(':policyId')
  async updatePolicy(@Param('policyId') policyId: string, @Body() updatePolicyDto: any) {
    return this.policiesService.updatePolicy(policyId, updatePolicyDto);
  }

  @Delete(':policyId')
  async deletePolicy(@Param('policyId') policyId: string) {
    await this.policiesService.deletePolicy(policyId);
    return { message: 'Policy deleted successfully' };
  }
}
