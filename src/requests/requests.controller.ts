import { Controller, Get, Post, Patch, Body, Param, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { RequestsService } from './requests.service';

@ApiTags('Requests')
@Controller('requests')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth('JWT-auth')
export class RequestsController {
  constructor(private readonly requestsService: RequestsService) {}

  @Post()
  async createRequest(@Body() createRequestDto: any) {
    return this.requestsService.createRequest(
      createRequestDto.childProfileId,
      createRequestDto,
    );
  }

  @Get('families/:familyId')
  async getFamilyRequests(
    @Param('familyId') familyId: string,
    @Query('status') status?: string,
  ) {
    return this.requestsService.getRequests(familyId, status as any);
  }

  @Patch(':requestId/approve')
  async approveRequest(
    @Param('requestId') requestId: string,
    @CurrentUser('userId') userId: string,
    @Body('reason') reason?: string,
  ) {
    return this.requestsService.approveRequest(requestId, userId, reason);
  }

  @Patch(':requestId/reject')
  async rejectRequest(
    @Param('requestId') requestId: string,
    @CurrentUser('userId') userId: string,
    @Body('reason') reason?: string,
  ) {
    return this.requestsService.rejectRequest(requestId, userId, reason);
  }
}
