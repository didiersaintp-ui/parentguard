import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  UseGuards,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';
import { FamiliesService } from './families.service';
import { CreateFamilyDto, UpdateFamilyDto, InviteMemberDto, JoinFamilyDto } from './dto';

@ApiTags('Families')
@Controller('families')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth('JWT-auth')
export class FamiliesController {
  constructor(private readonly familiesService: FamiliesService) {}

  @Post()
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @ApiOperation({ summary: 'Create a new family' })
  @ApiResponse({ status: 201, description: 'Family created successfully' })
  async createFamily(
    @CurrentUser('userId') userId: string,
    @Body() createFamilyDto: CreateFamilyDto,
  ) {
    return this.familiesService.createFamily(userId, createFamilyDto);
  }

  @Get()
  @ApiOperation({ summary: 'Get all families for current user' })
  async getFamilies(@CurrentUser('userId') userId: string) {
    return this.familiesService.getUserFamilies(userId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get family by ID' })
  async getFamily(@Param('id') familyId: string, @CurrentUser('userId') userId: string) {
    return this.familiesService.getFamily(familyId, userId);
  }

  @Patch(':id')
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @ApiOperation({ summary: 'Update family' })
  async updateFamily(
    @Param('id') familyId: string,
    @CurrentUser('userId') userId: string,
    @Body() updateFamilyDto: UpdateFamilyDto,
  ) {
    return this.familiesService.updateFamily(familyId, userId, updateFamilyDto);
  }

  @Delete(':id')
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Delete family' })
  async deleteFamily(@Param('id') familyId: string, @CurrentUser('userId') userId: string) {
    await this.familiesService.deleteFamily(familyId, userId);
    return { message: 'Family deleted successfully' };
  }

  @Post(':id/invite')
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @ApiOperation({ summary: 'Invite member to family' })
  async inviteMember(
    @Param('id') familyId: string,
    @CurrentUser('userId') userId: string,
    @Body() inviteMemberDto: InviteMemberDto,
  ) {
    return this.familiesService.inviteMember(familyId, userId, inviteMemberDto);
  }

  @Post('join')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Join family with invite code' })
  async joinFamily(
    @CurrentUser('userId') userId: string,
    @Body() joinFamilyDto: JoinFamilyDto,
  ) {
    return this.familiesService.joinFamily(userId, joinFamilyDto);
  }

  @Get(':id/members')
  @ApiOperation({ summary: 'Get family members' })
  async getMembers(@Param('id') familyId: string, @CurrentUser('userId') userId: string) {
    return this.familiesService.getFamilyMembers(familyId, userId);
  }

  @Delete(':id/members/:memberId')
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Remove member from family' })
  async removeMember(
    @Param('id') familyId: string,
    @Param('memberId') memberId: string,
    @CurrentUser('userId') userId: string,
  ) {
    await this.familiesService.removeMember(familyId, memberId, userId);
    return { message: 'Member removed successfully' };
  }

  @Post(':id/regenerate-code')
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Regenerate family invite code' })
  async regenerateInviteCode(
    @Param('id') familyId: string,
    @CurrentUser('userId') userId: string,
  ) {
    return this.familiesService.regenerateInviteCode(familyId, userId);
  }
}
