import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import Stripe from 'stripe';
import { SubscriptionTier } from '@prisma/client';

@Injectable()
export class StripeService {
  private readonly logger = new Logger(StripeService.name);
  private stripe: Stripe;

  constructor(private readonly configService: ConfigService) {
    const apiKey = this.configService.get('stripe.apiKey');
    this.stripe = new Stripe(apiKey, {
      apiVersion: '2023-10-16',
    });
  }

  /**
   * Create Stripe customer
   */
  async createCustomer(email: string) {
    return this.stripe.customers.create({
      email,
      metadata: {
        source: 'ParentGuard',
      },
    });
  }

  /**
   * Create subscription
   */
  async createSubscription(customerId: string, priceId: string) {
    return this.stripe.subscriptions.create({
      customer: customerId,
      items: [{ price: priceId }],
      payment_behavior: 'default_incomplete',
      expand: ['latest_invoice.payment_intent'],
    });
  }

  /**
   * Cancel subscription
   */
  async cancelSubscription(subscriptionId: string) {
    return this.stripe.subscriptions.update(subscriptionId, {
      cancel_at_period_end: true,
    });
  }

  /**
   * Attach payment method
   */
  async attachPaymentMethod(customerId: string, paymentMethodId: string) {
    await this.stripe.paymentMethods.attach(paymentMethodId, {
      customer: customerId,
    });

    // Set as default
    await this.stripe.customers.update(customerId, {
      invoice_settings: {
        default_payment_method: paymentMethodId,
      },
    });
  }

  /**
   * Get price ID for subscription tier
   */
  getPriceIdForTier(tier: SubscriptionTier): string {
    const priceIds = this.configService.get('stripe.priceIds');

    switch (tier) {
      case SubscriptionTier.FREE:
        return priceIds.free;
      case SubscriptionTier.PREMIUM:
        return priceIds.premium;
      case SubscriptionTier.FAMILY:
        return priceIds.family;
      default:
        throw new Error('Invalid subscription tier');
    }
  }

  /**
   * Construct webhook event
   */
  constructWebhookEvent(payload: Buffer, signature: string) {
    const webhookSecret = this.configService.get('stripe.webhookSecret');
    return this.stripe.webhooks.constructEvent(payload, signature, webhookSecret);
  }
}
