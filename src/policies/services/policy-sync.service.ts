import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';

@Injectable()
export class PolicySyncService {
  private readonly logger = new Logger(PolicySyncService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Sync policies to device
   */
  async syncPolicyToDevice(policyId: string, deviceId: string) {
    const policy = await this.prisma.policy.findUnique({
      where: { id: policyId },
    });

    if (!policy) {
      return;
    }

    // Create or update device policy version
    await this.prisma.devicePolicyVersion.upsert({
      where: {
        deviceId_policyId: {
          deviceId,
          policyId,
        },
      },
      create: {
        deviceId,
        policyId,
        version: policy.version,
      },
      update: {
        version: policy.version,
        syncedAt: new Date(),
      },
    });

    this.logger.log(`Policy ${policyId} synced to device ${deviceId}`);
  }

  /**
   * Sync all policies for a child to their devices
   */
  async syncChildPolicies(childProfileId: string) {
    const policies = await this.prisma.policy.findMany({
      where: {
        OR: [
          { childProfileId },
          { childProfileId: null }, // Family-wide policies
        ],
        status: 'ACTIVE',
      },
    });

    const devices = await this.prisma.device.findMany({
      where: {
        childProfileId,
        status: 'ACTIVE',
      },
    });

    for (const policy of policies) {
      for (const device of devices) {
        await this.syncPolicyToDevice(policy.id, device.id);
      }
    }

    this.logger.log(`Synced ${policies.length} policies to ${devices.length} devices for child ${childProfileId}`);
  }
}
