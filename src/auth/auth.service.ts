import {
  Injectable,
  UnauthorizedException,
  BadRequestException,
  ConflictException,
  NotFoundException,
  Logger,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { UserRole, AuthProvider, AuditAction } from '@prisma/client';
import { PrismaService } from '../common/prisma/prisma.service';
import { TokenService } from './services/token.service';
import { PasswordService } from './services/password.service';
import { EmailVerificationService } from './services/email-verification.service';
import { RegisterDto, LoginDto } from './dto';

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly tokenService: TokenService,
    private readonly passwordService: PasswordService,
    private readonly emailVerificationService: EmailVerificationService,
    private readonly configService: ConfigService,
  ) {}

  /**
   * Register a new user
   */
  async register(registerDto: RegisterDto) {
    const { email, password, role } = registerDto;

    // Check if user already exists
    const existingUser = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });

    if (existingUser) {
      throw new ConflictException('Email already registered');
    }

    // Hash password
    const passwordHash = await this.passwordService.hashPassword(password);

    // Create user
    const user = await this.prisma.user.create({
      data: {
        email: email.toLowerCase(),
        passwordHash,
        role,
        authProvider: AuthProvider.LOCAL,
      },
    });

    // Send verification email
    await this.emailVerificationService.sendVerificationEmail(user.id, email);

    // Create audit log
    await this.createAuditLog(user.id, AuditAction.CREATE, 'users', user.id);

    this.logger.log(`User registered: ${user.id}`);

    return {
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
      message: 'Registration successful. Please verify your email.',
    };
  }

  /**
   * Login with email and password
   */
  async login(loginDto: LoginDto) {
    const { email, password, twoFactorToken } = loginDto;

    // Find user
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });

    if (!user || !user.passwordHash) {
      throw new UnauthorizedException('Invalid credentials');
    }

    // Check if account is active
    if (!user.isActive || user.isSuspended) {
      throw new UnauthorizedException('Account is suspended or inactive');
    }

    // Verify password
    const isPasswordValid = await this.passwordService.verifyPassword(
      password,
      user.passwordHash,
    );

    if (!isPasswordValid) {
      throw new UnauthorizedException('Invalid credentials');
    }

    // Check 2FA if enabled
    if (user.twoFactorEnabled) {
      if (!twoFactorToken) {
        return {
          requiresTwoFactor: true,
          message: 'Two-factor authentication required',
        };
      }

      const { otplib } = await import('otplib');
      const isValid = otplib.authenticator.check(twoFactorToken, user.twoFactorSecret!);

      if (!isValid) {
        throw new UnauthorizedException('Invalid 2FA token');
      }
    }

    // Generate tokens
    const tokens = await this.tokenService.generateTokens(user.id, user.email, user.role);

    // Update last login
    await this.prisma.user.update({
      where: { id: user.id },
      data: { lastLoginAt: new Date() },
    });

    // Create audit log
    await this.createAuditLog(user.id, AuditAction.LOGIN, 'users', user.id);

    this.logger.log(`User logged in: ${user.id}`);

    return {
      ...tokens,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
        emailVerified: user.emailVerified,
        twoFactorEnabled: user.twoFactorEnabled,
      },
    };
  }

  /**
   * Social login (Google, Apple)
   */
  async socialLogin(profile: any) {
    const { email, providerId, provider } = profile;

    let user = await this.prisma.user.findFirst({
      where: {
        OR: [{ email }, { providerId }],
      },
    });

    if (!user) {
      // Create new user
      user = await this.prisma.user.create({
        data: {
          email,
          providerId,
          authProvider: provider as AuthProvider,
          emailVerified: true, // Social logins are pre-verified
          role: UserRole.PARENT, // Default to parent for social logins
        },
      });

      this.logger.log(`New social login user created: ${user.id}`);
    }

    // Generate tokens
    const tokens = await this.tokenService.generateTokens(user.id, user.email, user.role);

    // Update last login
    await this.prisma.user.update({
      where: { id: user.id },
      data: { lastLoginAt: new Date() },
    });

    await this.createAuditLog(user.id, AuditAction.LOGIN, 'users', user.id);

    return {
      ...tokens,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
    };
  }

  /**
   * Logout user
   */
  async logout(userId: string) {
    // Revoke all active refresh tokens
    await this.prisma.refreshToken.updateMany({
      where: {
        userId,
        revokedAt: null,
      },
      data: {
        revokedAt: new Date(),
      },
    });

    // Delete sessions
    await this.prisma.session.deleteMany({
      where: { userId },
    });

    await this.createAuditLog(userId, AuditAction.LOGOUT, 'users', userId);

    this.logger.log(`User logged out: ${userId}`);
  }

  /**
   * Request password reset
   */
  async forgotPassword(email: string) {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });

    if (!user) {
      // Don't reveal if email exists
      return;
    }

    // Generate reset token
    const { randomBytes } = await import('crypto');
    const resetToken = randomBytes(32).toString('hex');
    const expiresAt = new Date();
    expiresAt.setSeconds(
      expiresAt.getSeconds() + this.configService.get('security.passwordResetExpiry', 3600),
    );

    // Save token
    await this.prisma.user.update({
      where: { id: user.id },
      data: {
        passwordResetToken: resetToken,
        passwordResetExpiry: expiresAt,
      },
    });

    // Send email (implement with your email service)
    // await this.emailService.sendPasswordResetEmail(user.email, resetToken);

    this.logger.log(`Password reset requested: ${user.id}`);
  }

  /**
   * Reset password with token
   */
  async resetPassword(token: string, newPassword: string) {
    const user = await this.prisma.user.findFirst({
      where: {
        passwordResetToken: token,
        passwordResetExpiry: {
          gt: new Date(),
        },
      },
    });

    if (!user) {
      throw new BadRequestException('Invalid or expired reset token');
    }

    // Hash new password
    const passwordHash = await this.passwordService.hashPassword(newPassword);

    // Update password and clear reset token
    await this.prisma.user.update({
      where: { id: user.id },
      data: {
        passwordHash,
        passwordResetToken: null,
        passwordResetExpiry: null,
      },
    });

    // Revoke all refresh tokens for security
    await this.prisma.refreshToken.updateMany({
      where: { userId: user.id },
      data: { revokedAt: new Date() },
    });

    this.logger.log(`Password reset completed: ${user.id}`);
  }

  /**
   * Change password for authenticated user
   */
  async changePassword(userId: string, currentPassword: string, newPassword: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user || !user.passwordHash) {
      throw new BadRequestException('User not found or cannot change password');
    }

    // Verify current password
    const isValid = await this.passwordService.verifyPassword(currentPassword, user.passwordHash);

    if (!isValid) {
      throw new UnauthorizedException('Current password is incorrect');
    }

    // Hash new password
    const passwordHash = await this.passwordService.hashPassword(newPassword);

    // Update password
    await this.prisma.user.update({
      where: { id: userId },
      data: { passwordHash },
    });

    this.logger.log(`Password changed: ${userId}`);
  }

  /**
   * Get user profile
   */
  async getUserProfile(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        email: true,
        role: true,
        emailVerified: true,
        twoFactorEnabled: true,
        authProvider: true,
        createdAt: true,
        lastLoginAt: true,
      },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    return user;
  }

  /**
   * Delete user account (GDPR right to be forgotten)
   */
  async deleteAccount(userId: string) {
    // Soft delete
    await this.prisma.user.update({
      where: { id: userId },
      data: {
        deletedAt: new Date(),
        isActive: false,
        email: `deleted_${userId}@deleted.local`, // Anonymize email
      },
    });

    // Create audit log
    await this.createAuditLog(userId, AuditAction.DATA_DELETED, 'users', userId);

    this.logger.log(`Account deleted: ${userId}`);
  }

  /**
   * Validate user for strategies
   */
  async validateUser(email: string, password: string) {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });

    if (!user || !user.passwordHash) {
      return null;
    }

    const isValid = await this.passwordService.verifyPassword(password, user.passwordHash);

    if (!isValid) {
      return null;
    }

    return {
      userId: user.id,
      email: user.email,
      role: user.role,
    };
  }

  /**
   * Create audit log entry
   */
  private async createAuditLog(
    userId: string,
    action: AuditAction,
    resourceType: string,
    resourceId: string,
    metadata?: any,
  ) {
    try {
      await this.prisma.auditLog.create({
        data: {
          userId,
          action,
          resourceType,
          resourceId,
          metadata,
        },
      });
    } catch (error) {
      this.logger.error(`Failed to create audit log: ${error.message}`);
    }
  }
}
