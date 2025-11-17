import { IsString, IsNotEmpty, IsEmail, IsDateString, IsOptional, IsUrl } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateFamilyDto {
  @ApiProperty({ example: 'Smith Family' })
  @IsString()
  @IsNotEmpty()
  name: string;
}

export class UpdateFamilyDto {
  @ApiProperty({ example: 'Updated Family Name', required: false })
  @IsString()
  @IsOptional()
  name?: string;
}

export class InviteMemberDto {
  @ApiProperty({ example: 'parent@example.com' })
  @IsEmail()
  email: string;
}

export class JoinFamilyDto {
  @ApiProperty({ example: 'ABC123XYZ' })
  @IsString()
  @IsNotEmpty()
  inviteCode: string;
}

export class CreateChildDto {
  @ApiProperty({ example: 'John Smith' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: '2010-05-15' })
  @IsDateString()
  dateOfBirth: string;

  @ApiProperty({ required: false })
  @IsUrl()
  @IsOptional()
  avatarUrl?: string;
}

export class UpdateChildDto {
  @ApiProperty({ example: 'John Smith', required: false })
  @IsString()
  @IsOptional()
  name?: string;

  @ApiProperty({ example: '2010-05-15', required: false })
  @IsDateString()
  @IsOptional()
  dateOfBirth?: string;

  @ApiProperty({ required: false })
  @IsUrl()
  @IsOptional()
  avatarUrl?: string;
}
