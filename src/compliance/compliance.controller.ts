import { Controller, Post, Get, Delete, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { ComplianceService } from './compliance.service';

@ApiTags('Compliance')
@Controller('compliance')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth('JWT-auth')
export class ComplianceController {
  constructor(private readonly complianceService: ComplianceService) {}

  @Post('consent')
  async recordConsent(@CurrentUser('userId') userId: string, @Body() consentDto: any) {
    return this.complianceService.recordConsent(
      userId,
      consentDto.type,
      consentDto.version,
      consentDto.granted,
    );
  }

  @Post('export')
  async requestDataExport(
    @CurrentUser('userId') userId: string,
    @Body('format') format?: string,
  ) {
    return this.complianceService.requestDataExport(userId, format);
  }

  @Delete('data')
  async deleteData(@CurrentUser('userId') userId: string) {
    await this.complianceService.deleteUserData(userId);
    return { message: 'Data deletion initiated' };
  }
}
