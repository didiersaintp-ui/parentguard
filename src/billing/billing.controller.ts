import { Controller, Get, Post, Delete, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { BillingService } from './billing.service';

@ApiTags('Billing')
@Controller('billing')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth('JWT-auth')
export class BillingController {
  constructor(private readonly billingService: BillingService) {}

  @Post('subscriptions')
  async createSubscription(
    @CurrentUser('userId') userId: string,
    @Body() body: any,
  ) {
    return this.billingService.createSubscription(
      body.familyId,
      userId,
      body.tier,
      body.paymentMethodId,
    );
  }

  @Delete('subscriptions/:id')
  async cancelSubscription(@Param('id') subscriptionId: string, @Body('reason') reason?: string) {
    await this.billingService.cancelSubscription(subscriptionId, reason);
    return { message: 'Subscription cancelled' };
  }

  @Get('families/:familyId/entitlements/:feature')
  async checkEntitlement(@Param('familyId') familyId: string, @Param('feature') feature: string) {
    const hasAccess = await this.billingService.checkEntitlement(familyId, feature);
    return { hasAccess };
  }
}
