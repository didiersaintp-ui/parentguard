import { Controller, Get, Post, Body, Param, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { DnsService } from './dns.service';

@ApiTags('DNS')
@Controller('dns')
export class DnsController {
  constructor(private readonly dnsService: DnsService) {}

  @Post('check')
  async checkDomain(@Body() body: { familyId: string; domain: string }) {
    return this.dnsService.checkDomain(body.familyId, body.domain);
  }

  @Post('whitelist')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async addToWhitelist(
    @Body() body: { familyId: string; domain: string; reason?: string },
    @CurrentUser('userId') userId: string,
  ) {
    return this.dnsService.addToWhitelist(body.familyId, body.domain, userId, body.reason);
  }

  @Post('blacklist')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async addToBlacklist(
    @Body() body: { familyId: string; domain: string; reason?: string },
    @CurrentUser('userId') userId: string,
  ) {
    return this.dnsService.addToBlacklist(body.familyId, body.domain, userId, body.reason);
  }

  @Get('children/:childId/logs')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('JWT-auth')
  async getQueryLogs(@Param('childId') childId: string, @Query('limit') limit?: number) {
    return this.dnsService.getQueryLogs(childId, limit ? parseInt(limit.toString()) : 100);
  }
}
