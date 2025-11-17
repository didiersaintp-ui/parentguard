import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { ConsentType, AuditAction, DataExportStatus } from '@prisma/client';

@Injectable()
export class ComplianceService {
  private readonly logger = new Logger(ComplianceService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Record user consent
   */
  async recordConsent(userId: string, consentType: ConsentType, version: string, granted: boolean) {
    const consent = await this.prisma.consentRecord.create({
      data: {
        userId,
        consentType,
        version,
        granted,
        grantedAt: granted ? new Date() : null,
        revokedAt: granted ? null : new Date(),
      },
    });

    this.logger.log(`Consent recorded: ${consentType} for user ${userId}`);

    return consent;
  }

  /**
   * Request data export (GDPR)
   */
  async requestDataExport(userId: string, format = 'json') {
    const exportRequest = await this.prisma.dataExport.create({
      data: {
        userId,
        format,
      },
    });

    // Queue export job
    // In production, use BullMQ to process async

    this.logger.log(`Data export requested: ${exportRequest.id}`);

    return exportRequest;
  }

  /**
   * Process data export
   */
  async processDataExport(exportId: string) {
    const exportRequest = await this.prisma.dataExport.findUnique({
      where: { id: exportId },
      include: {
        user: true,
      },
    });

    if (!exportRequest) {
      throw new Error('Export request not found');
    }

    try {
      await this.prisma.dataExport.update({
        where: { id: exportId },
        data: { status: DataExportStatus.PROCESSING },
      });

      // Collect all user data
      const userData = await this.collectUserData(exportRequest.userId);

      // Generate export file
      const fileUrl = await this.generateExportFile(userData, exportRequest.format);

      // Update export record
      const expiresAt = new Date();
      expiresAt.setDate(expiresAt.getDate() + 7); // 7 days

      await this.prisma.dataExport.update({
        where: { id: exportId },
        data: {
          status: DataExportStatus.COMPLETED,
          fileUrl,
          fileSizeBytes: BigInt(JSON.stringify(userData).length),
          expiresAt,
          processedAt: new Date(),
        },
      });

      this.logger.log(`Data export completed: ${exportId}`);
    } catch (error) {
      await this.prisma.dataExport.update({
        where: { id: exportId },
        data: {
          status: DataExportStatus.FAILED,
          errorMessage: error.message,
        },
      });

      this.logger.error(`Data export failed: ${error.message}`);
    }
  }

  /**
   * Collect all user data for export
   */
  private async collectUserData(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        familyMemberships: true,
        childProfiles: true,
        consentRecords: true,
        auditLogs: {
          take: 1000,
          orderBy: { timestamp: 'desc' },
        },
      },
    });

    return {
      user,
      exportedAt: new Date().toISOString(),
    };
  }

  /**
   * Generate export file
   */
  private async generateExportFile(data: any, format: string): Promise<string> {
    // In production, upload to S3 or similar storage
    // For now, return placeholder URL
    return `https://exports.parentguard.com/export_${Date.now()}.${format}`;
  }

  /**
   * Delete user data (GDPR right to be forgotten)
   */
  async deleteUserData(userId: string) {
    // Soft delete user
    await this.prisma.user.update({
      where: { id: userId },
      data: {
        deletedAt: new Date(),
        email: `deleted_${userId}@deleted.local`,
      },
    });

    // Anonymize child profiles
    await this.prisma.childProfile.updateMany({
      where: { parentId: userId },
      data: {
        name: 'Deleted User',
        deletedAt: new Date(),
      },
    });

    // Create audit log
    await this.prisma.auditLog.create({
      data: {
        userId,
        action: AuditAction.DATA_DELETED,
        resourceType: 'users',
        resourceId: userId,
      },
    });

    this.logger.log(`User data deleted: ${userId}`);
  }
}
