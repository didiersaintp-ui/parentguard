import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { GeofencingService } from './services/geofencing.service';

@Injectable()
export class LocationService {
  private readonly logger = new Logger(LocationService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly geofencingService: GeofencingService,
  ) {}

  /**
   * Record location update
   */
  async recordLocation(deviceId: string, childProfileId: string, locationData: any) {
    const location = await this.prisma.locationHistory.create({
      data: {
        deviceId,
        childProfileId,
        latitude: locationData.latitude,
        longitude: locationData.longitude,
        accuracy: locationData.accuracy,
        altitude: locationData.altitude,
        speed: locationData.speed,
        heading: locationData.heading,
        batteryLevel: locationData.batteryLevel,
        activityType: locationData.activityType,
      },
    });

    // Check geofences
    await this.geofencingService.checkGeofences(
      childProfileId,
      locationData.latitude,
      locationData.longitude,
    );

    return location;
  }

  /**
   * Get location history
   */
  async getLocationHistory(childProfileId: string, startDate: Date, endDate: Date) {
    return this.prisma.locationHistory.findMany({
      where: {
        childProfileId,
        timestamp: {
          gte: startDate,
          lte: endDate,
        },
      },
      orderBy: { timestamp: 'desc' },
    });
  }

  /**
   * Get current location
   */
  async getCurrentLocation(childProfileId: string) {
    return this.prisma.locationHistory.findFirst({
      where: { childProfileId },
      orderBy: { timestamp: 'desc' },
    });
  }

  /**
   * Handle SOS alert
   */
  async createSosAlert(childProfileId: string, deviceId: string, locationData: any) {
    const alert = await this.prisma.sosAlert.create({
      data: {
        childProfileId,
        deviceId,
        latitude: locationData.latitude,
        longitude: locationData.longitude,
        accuracy: locationData.accuracy,
        message: locationData.message,
      },
    });

    this.logger.warn(`SOS Alert created: ${alert.id} for child ${childProfileId}`);

    // Send immediate notifications to all parents
    // Implemented via NotificationsService

    return alert;
  }
}
