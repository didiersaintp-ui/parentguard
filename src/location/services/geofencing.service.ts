import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';
import { getDistance } from 'geolib';

@Injectable()
export class GeofencingService {
  private readonly logger = new Logger(GeofencingService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Check if location triggers any geofences
   */
  async checkGeofences(childProfileId: string, latitude: number, longitude: number) {
    const child = await this.prisma.childProfile.findUnique({
      where: { id: childProfileId },
    });

    if (!child) return;

    const geofences = await this.prisma.geofence.findMany({
      where: {
        familyId: child.familyId,
        isActive: true,
      },
    });

    for (const geofence of geofences) {
      const distance = getDistance(
        { latitude, longitude },
        { latitude: geofence.centerLatitude, longitude: geofence.centerLongitude },
      );

      const isInside = distance <= geofence.radiusMeters;

      // Check for entry/exit events
      const lastAlert = await this.prisma.geofenceAlert.findFirst({
        where: {
          geofenceId: geofence.id,
          childProfileId,
        },
        orderBy: { createdAt: 'desc' },
      });

      const wasInside = lastAlert?.alertType === 'ENTERED';

      if (isInside && !wasInside && geofence.alertOnEntry) {
        await this.createGeofenceAlert(geofence.id, childProfileId, latitude, longitude, 'ENTERED');
      } else if (!isInside && wasInside && geofence.alertOnExit) {
        await this.createGeofenceAlert(geofence.id, childProfileId, latitude, longitude, 'EXITED');
      }
    }
  }

  /**
   * Create geofence alert
   */
  private async createGeofenceAlert(
    geofenceId: string,
    childProfileId: string,
    latitude: number,
    longitude: number,
    alertType: string,
  ) {
    const alert = await this.prisma.geofenceAlert.create({
      data: {
        geofenceId,
        childProfileId,
        latitude,
        longitude,
        alertType,
      },
    });

    this.logger.log(`Geofence alert: ${alertType} for geofence ${geofenceId}`);

    // Send notification to parents
    // Implemented via NotificationsService

    return alert;
  }

  /**
   * Create geofence
   */
  async createGeofence(familyId: string, geofenceData: any) {
    return this.prisma.geofence.create({
      data: {
        familyId,
        ...geofenceData,
      },
    });
  }
}
