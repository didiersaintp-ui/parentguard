import { Module } from '@nestjs/common';
import { DnsController } from './dns.controller';
import { DnsService } from './dns.service';
import { DnsResolverService } from './services/dns-resolver.service';
import { BlocklistService } from './services/blocklist.service';

@Module({
  controllers: [DnsController],
  providers: [DnsService, DnsResolverService, BlocklistService],
  exports: [DnsService],
})
export class DnsModule {}
