import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { RequestType, RequestStatus, RequestPriority } from '@prisma/client';
import { NotificationsService } from '../notifications/notifications.service';

@Injectable()
export class RequestsService {
  private readonly logger = new Logger(RequestsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  /**
   * Create a request
   */
  async createRequest(childProfileId: string, requestData: any) {
    const child = await this.prisma.childProfile.findUnique({
      where: { id: childProfileId },
      include: { family: true },
    });

    if (!child) {
      throw new NotFoundException('Child profile not found');
    }

    // Set expiry (1 hour default)
    const expiresAt = new Date();
    expiresAt.setHours(expiresAt.getHours() + 1);

    const request = await this.prisma.request.create({
      data: {
        familyId: child.familyId,
        childProfileId,
        requestedBy: child.parentId,
        type: requestData.type as RequestType,
        priority: requestData.priority || RequestPriority.NORMAL,
        title: requestData.title,
        description: requestData.description,
        requestData: requestData.data || {},
        expiresAt,
      },
    });

    // Send notification to parents
    await this.notificationsService.notifyParents(child.familyId, {
      type: 'REQUEST_PENDING',
      title: request.title,
      body: request.description || 'New request from child',
      data: { requestId: request.id },
    });

    this.logger.log(`Request created: ${request.id}`);

    return request;
  }

  /**
   * Get requests for family
   */
  async getRequests(familyId: string, status?: RequestStatus) {
    return this.prisma.request.findMany({
      where: {
        familyId,
        ...(status && { status }),
      },
      include: {
        childProfile: true,
        responder: {
          select: {
            id: true,
            email: true,
          },
        },
      },
      orderBy: { requestedAt: 'desc' },
    });
  }

  /**
   * Approve request
   */
  async approveRequest(requestId: string, userId: string, reason?: string) {
    const request = await this.prisma.request.findUnique({
      where: { id: requestId },
      include: { childProfile: true },
    });

    if (!request) {
      throw new NotFoundException('Request not found');
    }

    if (request.status !== RequestStatus.PENDING) {
      throw new Error('Request already processed');
    }

    const updatedRequest = await this.prisma.request.update({
      where: { id: requestId },
      data: {
        status: RequestStatus.APPROVED,
        responderId: userId,
        responseReason: reason,
        respondedAt: new Date(),
      },
    });

    // Send notification to child's device
    await this.notificationsService.notifyChild(request.childProfileId, {
      type: 'REQUEST_APPROVED',
      title: 'Request Approved',
      body: request.title,
      data: { requestId: request.id },
    });

    this.logger.log(`Request approved: ${requestId} by ${userId}`);

    return updatedRequest;
  }

  /**
   * Reject request
   */
  async rejectRequest(requestId: string, userId: string, reason?: string) {
    const request = await this.prisma.request.findUnique({
      where: { id: requestId },
    });

    if (!request) {
      throw new NotFoundException('Request not found');
    }

    const updatedRequest = await this.prisma.request.update({
      where: { id: requestId },
      data: {
        status: RequestStatus.REJECTED,
        responderId: userId,
        responseReason: reason,
        respondedAt: new Date(),
      },
    });

    // Send notification
    await this.notificationsService.notifyChild(request.childProfileId, {
      type: 'REQUEST_REJECTED',
      title: 'Request Denied',
      body: reason || request.title,
      data: { requestId: request.id },
    });

    this.logger.log(`Request rejected: ${requestId} by ${userId}`);

    return updatedRequest;
  }

  /**
   * Auto-expire old requests (scheduled job)
   */
  async expireOldRequests() {
    const result = await this.prisma.request.updateMany({
      where: {
        status: RequestStatus.PENDING,
        expiresAt: {
          lt: new Date(),
        },
      },
      data: {
        status: RequestStatus.EXPIRED,
      },
    });

    this.logger.log(`Expired ${result.count} old requests`);
  }
}
