import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';
import { ConsentType } from '@prisma/client';

@Injectable()
export class CoppaService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Verify parental consent for child under 13
   */
  async verifyParentalConsent(childProfileId: string, parentId: string): Promise<boolean> {
    const child = await this.prisma.childProfile.findUnique({
      where: { id: childProfileId },
    });

    if (!child) {
      return false;
    }

    const age = this.calculateAge(child.dateOfBirth);

    if (age >= 13) {
      return true; // Not subject to COPPA
    }

    // Check if parent has given consent
    const consent = await this.prisma.consentRecord.findFirst({
      where: {
        userId: parentId,
        consentType: ConsentType.COPPA_PARENTAL,
        childProfileId,
        granted: true,
      },
    });

    return !!consent;
  }

  /**
   * Calculate age from date of birth
   */
  private calculateAge(dateOfBirth: Date): number {
    const today = new Date();
    let age = today.getFullYear() - dateOfBirth.getFullYear();
    const monthDiff = today.getMonth() - dateOfBirth.getMonth();

    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < dateOfBirth.getDate())) {
      age--;
    }

    return age;
  }
}
