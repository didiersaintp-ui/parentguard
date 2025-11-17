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
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';
import { ChildrenService } from './children.service';
import { CreateChildDto, UpdateChildDto } from './dto';

@ApiTags('Children')
@Controller('families/:familyId/children')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth('JWT-auth')
export class ChildrenController {
  constructor(private readonly childrenService: ChildrenService) {}

  @Post()
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @ApiOperation({ summary: 'Create child profile' })
  async createChild(
    @Param('familyId') familyId: string,
    @CurrentUser('userId') userId: string,
    @Body() createChildDto: CreateChildDto,
  ) {
    return this.childrenService.createChild(familyId, userId, createChildDto);
  }

  @Get()
  @ApiOperation({ summary: 'Get all children in family' })
  async getChildren(@Param('familyId') familyId: string, @CurrentUser('userId') userId: string) {
    return this.childrenService.getChildren(familyId, userId);
  }

  @Get(':childId')
  @ApiOperation({ summary: 'Get child profile' })
  async getChild(
    @Param('familyId') familyId: string,
    @Param('childId') childId: string,
    @CurrentUser('userId') userId: string,
  ) {
    return this.childrenService.getChild(familyId, childId, userId);
  }

  @Patch(':childId')
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @ApiOperation({ summary: 'Update child profile' })
  async updateChild(
    @Param('familyId') familyId: string,
    @Param('childId') childId: string,
    @CurrentUser('userId') userId: string,
    @Body() updateChildDto: UpdateChildDto,
  ) {
    return this.childrenService.updateChild(familyId, childId, userId, updateChildDto);
  }

  @Delete(':childId')
  @Roles(UserRole.PARENT, UserRole.ADMIN)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Delete child profile' })
  async deleteChild(
    @Param('familyId') familyId: string,
    @Param('childId') childId: string,
    @CurrentUser('userId') userId: string,
  ) {
    await this.childrenService.deleteChild(familyId, childId, userId);
    return { message: 'Child profile deleted successfully' };
  }
}
