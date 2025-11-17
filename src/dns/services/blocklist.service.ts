import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { PrismaService } from '../../common/prisma/prisma.service';
import { ContentCategory } from '@prisma/client';

@Injectable()
export class BlocklistService {
  private readonly logger = new Logger(BlocklistService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Update blocklists from external providers (daily)
   */
  @Cron(CronExpression.EVERY_DAY_AT_2AM)
  async updateBlocklists() {
    this.logger.log('Starting blocklist update');

    // In production, fetch from external blocklist providers
    // Example sources: URLhaus, PhishTank, Quad9, etc.

    // Simplified example
    const newDomains = [
      { domain: 'malware-example.com', category: ContentCategory.MALWARE, source: 'URLhaus' },
      { domain: 'phishing-site.com', category: ContentCategory.PHISHING, source: 'PhishTank' },
    ];

    for (const item of newDomains) {
      await this.prisma.dnsBlocklist.upsert({
        where: { domain: item.domain },
        create: {
          domain: item.domain,
          category: item.category,
          source: item.source,
          severity: 10,
        },
        update: {
          isActive: true,
        },
      });
    }

    this.logger.log(`Blocklist update completed with ${newDomains.length} entries`);
  }

  /**
   * Get blocklist statistics
   */
  async getStats() {
    const total = await this.prisma.dnsBlocklist.count({
      where: { isActive: true },
    });

    const byCategory = await this.prisma.dnsBlocklist.groupBy({
      by: ['category'],
      where: { isActive: true },
      _count: true,
    });

    return {
      total,
      byCategory,
    };
  }
}
