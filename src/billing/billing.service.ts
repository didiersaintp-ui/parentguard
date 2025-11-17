import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../common/prisma/prisma.service';
import { StripeService } from './services/stripe.service';
import { SubscriptionTier, SubscriptionStatus } from '@prisma/client';

@Injectable()
export class BillingService {
  private readonly logger = new Logger(BillingService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly stripeService: StripeService,
  ) {}

  /**
   * Create billing customer
   */
  async createCustomer(userId: string, email: string) {
    const stripeCustomer = await this.stripeService.createCustomer(email);

    const customer = await this.prisma.billingCustomer.create({
      data: {
        userId,
        stripeCustomerId: stripeCustomer.id,
        email,
      },
    });

    this.logger.log(`Billing customer created: ${customer.id}`);

    return customer;
  }

  /**
   * Create subscription
   */
  async createSubscription(
    familyId: string,
    userId: string,
    tier: SubscriptionTier,
    paymentMethodId?: string,
  ) {
    let customer = await this.prisma.billingCustomer.findUnique({
      where: { userId },
    });

    if (!customer) {
      const user = await this.prisma.user.findUnique({
        where: { id: userId },
      });
      customer = await this.createCustomer(userId, user!.email);
    }

    // Attach payment method if provided
    if (paymentMethodId) {
      await this.stripeService.attachPaymentMethod(customer.stripeCustomerId, paymentMethodId);
    }

    const priceId = this.stripeService.getPriceIdForTier(tier);
    const stripeSubscription = await this.stripeService.createSubscription(
      customer.stripeCustomerId,
      priceId,
    );

    const subscription = await this.prisma.familySubscription.create({
      data: {
        familyId,
        customerId: customer.id,
        tier,
        status: SubscriptionStatus.ACTIVE,
        stripeSubscriptionId: stripeSubscription.id,
        stripePriceId: priceId,
        currentPeriodStart: new Date(stripeSubscription.current_period_start * 1000),
        currentPeriodEnd: new Date(stripeSubscription.current_period_end * 1000),
      },
    });

    this.logger.log(`Subscription created: ${subscription.id} for family ${familyId}`);

    return subscription;
  }

  /**
   * Cancel subscription
   */
  async cancelSubscription(subscriptionId: string, reason?: string) {
    const subscription = await this.prisma.familySubscription.findUnique({
      where: { id: subscriptionId },
    });

    if (!subscription) {
      throw new Error('Subscription not found');
    }

    await this.stripeService.cancelSubscription(subscription.stripeSubscriptionId);

    await this.prisma.familySubscription.update({
      where: { id: subscriptionId },
      data: {
        cancelAtPeriodEnd: true,
        canceledAt: new Date(),
        cancellationReason: reason,
      },
    });

    this.logger.log(`Subscription cancelled: ${subscriptionId}`);
  }

  /**
   * Check subscription entitlement
   */
  async checkEntitlement(familyId: string, feature: string): Promise<boolean> {
    const subscription = await this.prisma.familySubscription.findFirst({
      where: {
        familyId,
        status: SubscriptionStatus.ACTIVE,
      },
    });

    if (!subscription) {
      return false; // Free tier
    }

    // Define feature gates per tier
    const tierFeatures = {
      [SubscriptionTier.FREE]: ['basic_monitoring', 'single_child'],
      [SubscriptionTier.PREMIUM]: [
        'basic_monitoring',
        'single_child',
        'advanced_reports',
        'location_tracking',
      ],
      [SubscriptionTier.FAMILY]: [
        'basic_monitoring',
        'unlimited_children',
        'advanced_reports',
        'location_tracking',
        'geofencing',
        'priority_support',
      ],
    };

    return tierFeatures[subscription.tier]?.includes(feature) || false;
  }
}
