import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { PolicyType, PolicyStatus } from '@prisma/client';

@Injectable()
export class PoliciesService {
  private readonly logger = new Logger(PoliciesService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Create policy
   */
  async createPolicy(familyId: string, userId: string, createPolicyDto: any) {
    const policy = await this.prisma.policy.create({
      data: {
        ...createPolicyDto,
        familyId,
        createdBy: userId,
      },
    });

    this.logger.log(`Policy created: ${policy.id} for family: ${familyId}`);

    return policy;
  }

  /**
   * Get policies for family
   */
  async getPolicies(familyId: string, childProfileId?: string) {
    return this.prisma.policy.findMany({
      where: {
        familyId,
        ...(childProfileId && { childProfileId }),
        status: PolicyStatus.ACTIVE,
      },
      orderBy: { priority: 'desc' },
    });
  }

  /**
   * Update policy
   */
  async updatePolicy(policyId: string, updatePolicyDto: any) {
    const policy = await this.prisma.policy.update({
      where: { id: policyId },
      data: {
        ...updatePolicyDto,
        version: { increment: 1 },
      },
    });

    this.logger.log(`Policy updated: ${policyId} to version ${policy.version}`);

    return policy;
  }

  /**
   * Delete policy
   */
  async deletePolicy(policyId: string) {
    await this.prisma.policy.update({
      where: { id: policyId },
      data: { status: PolicyStatus.ARCHIVED },
    });

    this.logger.log(`Policy archived: ${policyId}`);
  }

  /**
   * Get policy by ID
   */
  async getPolicy(policyId: string) {
    const policy = await this.prisma.policy.findUnique({
      where: { id: policyId },
    });

    if (!policy) {
      throw new NotFoundException('Policy not found');
    }

    return policy;
  }
}
