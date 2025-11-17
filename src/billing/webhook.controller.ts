import { Controller, Post, Req, Headers, HttpCode } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { Request } from 'express';
import { Public } from '../common/decorators/public.decorator';
import { StripeService } from './services/stripe.service';
import { PrismaService } from '../common/prisma/prisma.service';
import { Logger } from '@nestjs/common';

@ApiTags('Billing')
@Controller('billing/webhooks')
export class WebhookController {
  private readonly logger = new Logger(WebhookController.name);

  constructor(
    private readonly stripeService: StripeService,
    private readonly prisma: PrismaService,
  ) {}

  @Public()
  @Post('stripe')
  @HttpCode(200)
  async handleStripeWebhook(@Req() req: Request, @Headers('stripe-signature') signature: string) {
    const event = this.stripeService.constructWebhookEvent(req.body as Buffer, signature);

    this.logger.log(`Stripe webhook received: ${event.type}`);

    switch (event.type) {
      case 'invoice.payment_succeeded':
        await this.handlePaymentSucceeded(event.data.object);
        break;
      case 'invoice.payment_failed':
        await this.handlePaymentFailed(event.data.object);
        break;
      case 'customer.subscription.deleted':
        await this.handleSubscriptionDeleted(event.data.object);
        break;
      default:
        this.logger.debug(`Unhandled event type: ${event.type}`);
    }

    return { received: true };
  }

  private async handlePaymentSucceeded(invoice: any) {
    this.logger.log(`Payment succeeded for invoice: ${invoice.id}`);
    // Update invoice record
  }

  private async handlePaymentFailed(invoice: any) {
    this.logger.log(`Payment failed for invoice: ${invoice.id}`);
    // Handle failed payment, notify user
  }

  private async handleSubscriptionDeleted(subscription: any) {
    this.logger.log(`Subscription deleted: ${subscription.id}`);
    // Update subscription status
  }
}
