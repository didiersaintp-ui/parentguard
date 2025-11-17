import {
  Injectable,
  NotFoundException,
  ForbiddenException,
  BadRequestException,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { FamilyMemberRole } from '@prisma/client';
import { nanoid } from 'nanoid';
import { CreateFamilyDto, UpdateFamilyDto, InviteMemberDto, JoinFamilyDto } from './dto';

@Injectable()
export class FamiliesService {
  private readonly logger = new Logger(FamiliesService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Create a new family
   */
  async createFamily(userId: string, createFamilyDto: CreateFamilyDto) {
    const { name } = createFamilyDto;

    // Generate unique invite code
    const inviteCode = nanoid(10);
    const codeExpiresAt = new Date();
    codeExpiresAt.setDate(codeExpiresAt.getDate() + 30); // 30 days

    const family = await this.prisma.family.create({
      data: {
        name,
        inviteCode,
        codeExpiresAt,
        members: {
          create: {
            userId,
            role: FamilyMemberRole.OWNER,
          },
        },
      },
      include: {
        members: {
          include: {
            user: {
              select: {
                id: true,
                email: true,
                role: true,
              },
            },
          },
        },
      },
    });

    this.logger.log(`Family created: ${family.id} by user: ${userId}`);

    return family;
  }

  /**
   * Get all families for a user
   */
  async getUserFamilies(userId: string) {
    const memberships = await this.prisma.familyMember.findMany({
      where: {
        userId,
        leftAt: null,
      },
      include: {
        family: {
          include: {
            members: {
              include: {
                user: {
                  select: {
                    id: true,
                    email: true,
                    role: true,
                  },
                },
              },
            },
            children: true,
          },
        },
      },
    });

    return memberships.map((m) => ({
      ...m.family,
      myRole: m.role,
    }));
  }

  /**
   * Get family by ID
   */
  async getFamily(familyId: string, userId: string) {
    await this.verifyFamilyAccess(familyId, userId);

    const family = await this.prisma.family.findUnique({
      where: { id: familyId },
      include: {
        members: {
          where: { leftAt: null },
          include: {
            user: {
              select: {
                id: true,
                email: true,
                role: true,
              },
            },
          },
        },
        children: {
          where: { deletedAt: null },
        },
      },
    });

    if (!family) {
      throw new NotFoundException('Family not found');
    }

    return family;
  }

  /**
   * Update family
   */
  async updateFamily(familyId: string, userId: string, updateFamilyDto: UpdateFamilyDto) {
    await this.verifyFamilyOwner(familyId, userId);

    const family = await this.prisma.family.update({
      where: { id: familyId },
      data: updateFamilyDto,
    });

    this.logger.log(`Family updated: ${familyId} by user: ${userId}`);

    return family;
  }

  /**
   * Delete family
   */
  async deleteFamily(familyId: string, userId: string) {
    await this.verifyFamilyOwner(familyId, userId);

    // Soft delete
    await this.prisma.family.update({
      where: { id: familyId },
      data: { deletedAt: new Date() },
    });

    this.logger.log(`Family deleted: ${familyId} by user: ${userId}`);
  }

  /**
   * Invite member to family
   */
  async inviteMember(familyId: string, userId: string, inviteMemberDto: InviteMemberDto) {
    await this.verifyFamilyOwner(familyId, userId);

    // In production, send email invitation
    const { email } = inviteMemberDto;

    const family = await this.prisma.family.findUnique({
      where: { id: familyId },
    });

    this.logger.log(`Invitation sent to ${email} for family: ${familyId}`);

    return {
      message: 'Invitation sent',
      inviteCode: family!.inviteCode,
    };
  }

  /**
   * Join family with invite code
   */
  async joinFamily(userId: string, joinFamilyDto: JoinFamilyDto) {
    const { inviteCode } = joinFamilyDto;

    const family = await this.prisma.family.findUnique({
      where: { inviteCode },
    });

    if (!family) {
      throw new BadRequestException('Invalid invite code');
    }

    if (family.codeExpiresAt && family.codeExpiresAt < new Date()) {
      throw new BadRequestException('Invite code has expired');
    }

    // Check if already a member
    const existingMember = await this.prisma.familyMember.findFirst({
      where: {
        familyId: family.id,
        userId,
        leftAt: null,
      },
    });

    if (existingMember) {
      throw new BadRequestException('Already a member of this family');
    }

    // Add as member
    await this.prisma.familyMember.create({
      data: {
        familyId: family.id,
        userId,
        role: FamilyMemberRole.PARENT,
      },
    });

    this.logger.log(`User ${userId} joined family: ${family.id}`);

    return {
      message: 'Successfully joined family',
      familyId: family.id,
    };
  }

  /**
   * Get family members
   */
  async getFamilyMembers(familyId: string, userId: string) {
    await this.verifyFamilyAccess(familyId, userId);

    return this.prisma.familyMember.findMany({
      where: {
        familyId,
        leftAt: null,
      },
      include: {
        user: {
          select: {
            id: true,
            email: true,
            role: true,
          },
        },
      },
    });
  }

  /**
   * Remove member from family
   */
  async removeMember(familyId: string, memberId: string, userId: string) {
    await this.verifyFamilyOwner(familyId, userId);

    // Cannot remove owner
    const member = await this.prisma.familyMember.findUnique({
      where: { id: memberId },
    });

    if (!member) {
      throw new NotFoundException('Member not found');
    }

    if (member.role === FamilyMemberRole.OWNER) {
      throw new BadRequestException('Cannot remove family owner');
    }

    // Soft remove
    await this.prisma.familyMember.update({
      where: { id: memberId },
      data: { leftAt: new Date() },
    });

    this.logger.log(`Member ${memberId} removed from family: ${familyId}`);
  }

  /**
   * Regenerate invite code
   */
  async regenerateInviteCode(familyId: string, userId: string) {
    await this.verifyFamilyOwner(familyId, userId);

    const inviteCode = nanoid(10);
    const codeExpiresAt = new Date();
    codeExpiresAt.setDate(codeExpiresAt.getDate() + 30);

    const family = await this.prisma.family.update({
      where: { id: familyId },
      data: {
        inviteCode,
        codeExpiresAt,
      },
    });

    this.logger.log(`Invite code regenerated for family: ${familyId}`);

    return {
      inviteCode: family.inviteCode,
      expiresAt: family.codeExpiresAt,
    };
  }

  /**
   * Verify user has access to family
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

  /**
   * Verify user is family owner
   */
  private async verifyFamilyOwner(familyId: string, userId: string) {
    const member = await this.verifyFamilyAccess(familyId, userId);

    if (member.role !== FamilyMemberRole.OWNER) {
      throw new ForbiddenException('Only family owner can perform this action');
    }

    return member;
  }
}
