import { Injectable, NotFoundException, ForbiddenException, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { CreateChildDto, UpdateChildDto } from './dto';

@Injectable()
export class ChildrenService {
  private readonly logger = new Logger(ChildrenService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Create child profile
   */
  async createChild(familyId: string, userId: string, createChildDto: CreateChildDto) {
    // Verify family access
    await this.verifyFamilyAccess(familyId, userId);

    const child = await this.prisma.childProfile.create({
      data: {
        ...createChildDto,
        dateOfBirth: new Date(createChildDto.dateOfBirth),
        familyId,
        parentId: userId,
      },
    });

    this.logger.log(`Child profile created: ${child.id} in family: ${familyId}`);

    return child;
  }

  /**
   * Get all children in family
   */
  async getChildren(familyId: string, userId: string) {
    await this.verifyFamilyAccess(familyId, userId);

    return this.prisma.childProfile.findMany({
      where: {
        familyId,
        deletedAt: null,
      },
      include: {
        devices: {
          where: { deletedAt: null },
        },
      },
    });
  }

  /**
   * Get child profile
   */
  async getChild(familyId: string, childId: string, userId: string) {
    await this.verifyFamilyAccess(familyId, userId);

    const child = await this.prisma.childProfile.findFirst({
      where: {
        id: childId,
        familyId,
        deletedAt: null,
      },
      include: {
        devices: {
          where: { deletedAt: null },
        },
        policies: {
          where: { status: 'ACTIVE' },
        },
      },
    });

    if (!child) {
      throw new NotFoundException('Child profile not found');
    }

    return child;
  }

  /**
   * Update child profile
   */
  async updateChild(
    familyId: string,
    childId: string,
    userId: string,
    updateChildDto: UpdateChildDto,
  ) {
    await this.verifyFamilyAccess(familyId, userId);

    const data = {
      ...updateChildDto,
      ...(updateChildDto.dateOfBirth && { dateOfBirth: new Date(updateChildDto.dateOfBirth) }),
    };

    const child = await this.prisma.childProfile.update({
      where: { id: childId },
      data,
    });

    this.logger.log(`Child profile updated: ${childId}`);

    return child;
  }

  /**
   * Delete child profile
   */
  async deleteChild(familyId: string, childId: string, userId: string) {
    await this.verifyFamilyAccess(familyId, userId);

    // Soft delete
    await this.prisma.childProfile.update({
      where: { id: childId },
      data: { deletedAt: new Date() },
    });

    this.logger.log(`Child profile deleted: ${childId}`);
  }

  /**
   * Verify family access
   */
  private async verifyFamilyAccess(familyId: string, userId: string) {
    const member = await this.prisma.familyMember.findFirst({
      where: {
        familyId,
        userId,
        leftAt: null,
      },
    });

    if (!member) {
      throw new ForbiddenException('Access denied to this family');
    }

    return member;
  }
}
