import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { ContentCategory } from '@prisma/client';
import * as crypto from 'crypto';

@Injectable()
export class DnsService {
  private readonly logger = new Logger(DnsService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Check if domain should be blocked
   */
  async checkDomain(familyId: string, domain: string): Promise<{
    blocked: boolean;
    reason?: string;
    category?: ContentCategory;
  }> {
    // Check whitelist first
    const whitelisted = await this.prisma.dnsWhitelist.findFirst({
      where: { familyId, domain },
    });

    if (whitelisted) {
      return { blocked: false };
    }

    // Check blacklist
    const blacklisted = await this.prisma.dnsBlacklist.findFirst({
      where: { familyId, domain },
    });

    if (blacklisted) {
      return {
        blocked: true,
        reason: blacklisted.reason || 'Blocked by family',
      };
    }

    // Check global blocklist
    const globalBlock = await this.prisma.dnsBlocklist.findFirst({
      where: { domain, isActive: true },
    });

    if (globalBlock) {
      return {
        blocked: true,
        reason: 'Blocked by content filter',
        category: globalBlock.category,
      };
    }

    return { blocked: false };
  }

  /**
   * Log DNS query (anonymized)
   */
  async logQuery(
    deviceId: string,
    childProfileId: string,
    domain: string,
    blocked: boolean,
    blockReason?: string,
    category?: ContentCategory,
  ) {
    // Hash domain for privacy
    const domainHash = crypto.createHash('sha256').update(domain).digest('hex');

    await this.prisma.dnsQueryLog.create({
      data: {
        deviceId,
        childProfileId,
        domainHash,
        wasBlocked: blocked,
        blockReason,
        category,
        responseTime: Math.floor(Math.random() * 100), // Replace with actual timing
      },
    });
  }

  /**
   * Add domain to whitelist
   */
  async addToWhitelist(familyId: string, domain: string, userId: string, reason?: string) {
    const entry = await this.prisma.dnsWhitelist.create({
      data: {
        familyId,
        domain,
        addedBy: userId,
        reason,
      },
    });

    this.logger.log(`Domain whitelisted: ${domain} for family ${familyId}`);

    return entry;
  }

  /**
   * Add domain to blacklist
   */
  async addToBlacklist(familyId: string, domain: string, userId: string, reason?: string) {
    const entry = await this.prisma.dnsBlacklist.create({
      data: {
        familyId,
        domain,
        addedBy: userId,
        reason,
      },
    });

    this.logger.log(`Domain blacklisted: ${domain} for family ${familyId}`);

    return entry;
  }

  /**
   * Get DNS query logs
   */
  async getQueryLogs(childProfileId: string, limit = 100) {
    return this.prisma.dnsQueryLog.findMany({
      where: { childProfileId },
      orderBy: { timestamp: 'desc' },
      take: limit,
    });
  }
}
