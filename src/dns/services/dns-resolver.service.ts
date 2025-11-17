import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as dns from 'dns';
import { promisify } from 'util';

const resolve4 = promisify(dns.resolve4);
const resolve6 = promisify(dns.resolve6);

@Injectable()
export class DnsResolverService {
  private readonly logger = new Logger(DnsResolverService.name);
  private upstreamServers: string[];

  constructor(private readonly configService: ConfigService) {
    this.upstreamServers = this.configService.get('dns.upstreamServers', [
      '1.1.1.1',
      '8.8.8.8',
    ]);
  }

  /**
   * Resolve domain to IP addresses
   */
  async resolve(domain: string): Promise<string[]> {
    try {
      const ipv4 = await resolve4(domain);
      return ipv4;
    } catch (error) {
      this.logger.warn(`Failed to resolve ${domain}: ${error.message}`);
      return [];
    }
  }

  /**
   * Resolve with IPv6
   */
  async resolve6Addresses(domain: string): Promise<string[]> {
    try {
      const ipv6 = await resolve6(domain);
      return ipv6;
    } catch (error) {
      this.logger.warn(`Failed to resolve IPv6 for ${domain}: ${error.message}`);
      return [];
    }
  }
}
