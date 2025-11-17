import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { TamperIncidentType, TamperSeverity } from '@prisma/client';
import { NotificationsService } from '../notifications/notifications.service';

@Injectable()
export class TamperService {
  private readonly logger = new Logger(TamperService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  /**
   * Report tamper incident
   */
  async reportIncident(deviceId: string, incidentData: any) {
    const device = await this.prisma.device.findUnique({
      where: { id: deviceId },
      include: {
        childProfile: {
          include: { family: true },
        },
      },
    });

    if (!device) {
      throw new Error('Device not found');
    }

    const incident = await this.prisma.tamperIncident.create({
      data: {
        deviceId,
        type: incidentData.type as TamperIncidentType,
        severity: this.calculateSeverity(incidentData.type),
        description: incidentData.description,
        evidenceData: incidentData.evidence || {},
      },
    });

    this.logger.warn(
      `Tamper incident detected: ${incident.type} on device ${deviceId}`,
    );

    // Auto-remediation for certain incident types
    if (this.shouldAutoRemediate(incident.type)) {
      await this.autoRemediate(incident.id);
    }

    // Notify parents
    await this.notificationsService.notifyParents(device.childProfile.familyId, {
      type: 'TAMPER_DETECTED',
      title: 'Security Alert',
      body: `Tamper detected: ${incident.description}`,
      data: { incidentId: incident.id },
    });

    return incident;
  }

  /**
   * Get incidents for device
   */
  async getIncidents(deviceId: string) {
    return this.prisma.tamperIncident.findMany({
      where: { deviceId },
      orderBy: { detectedAt: 'desc' },
    });
  }

  /**
   * Resolve incident
   */
  async resolveIncident(incidentId: string, userId: string, notes?: string) {
    return this.prisma.tamperIncident.update({
      where: { id: incidentId },
      data: {
        status: 'RESOLVED',
        resolvedAt: new Date(),
        resolvedBy: userId,
        resolutionNotes: notes,
      },
    });
  }

  /**
   * Calculate severity based on incident type
   */
  private calculateSeverity(type: TamperIncidentType): TamperSeverity {
    const severityMap = {
      [TamperIncidentType.ROOT_DETECTION]: TamperSeverity.CRITICAL,
      [TamperIncidentType.JAILBREAK_DETECTION]: TamperSeverity.CRITICAL,
      [TamperIncidentType.TIME_MANIPULATION]: TamperSeverity.HIGH,
      [TamperIncidentType.UNINSTALL_ATTEMPT]: TamperSeverity.HIGH,
      [TamperIncidentType.VPN_INTERFERENCE]: TamperSeverity.MEDIUM,
      [TamperIncidentType.MOCK_LOCATION]: TamperSeverity.MEDIUM,
      [TamperIncidentType.APP_TAMPERING]: TamperSeverity.HIGH,
      [TamperIncidentType.POLICY_BYPASS]: TamperSeverity.CRITICAL,
    };

    return severityMap[type] || TamperSeverity.MEDIUM;
  }

  /**
   * Check if incident should trigger auto-remediation
   */
  private shouldAutoRemediate(type: TamperIncidentType): boolean {
    return [
      TamperIncidentType.VPN_INTERFERENCE,
      TamperIncidentType.MOCK_LOCATION,
    ].includes(type);
  }

  /**
   * Auto-remediate incident
   */
  private async autoRemediate(incidentId: string) {
    await this.prisma.tamperIncident.update({
      where: { id: incidentId },
      data: {
        autoRemediation: true,
        remediationAction: 'DNS fallback activated',
      },
    });

    this.logger.log(`Auto-remediation triggered for incident: ${incidentId}`);
  }
}
