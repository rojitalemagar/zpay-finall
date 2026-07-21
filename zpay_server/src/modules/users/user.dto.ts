import type { User } from '@prisma/client';

export interface UserDto {
  id: string;
  fullName: string;
  phone: string;
  email: string;
  phoneVerified: boolean;
  hasPin: boolean;
  createdAt: string;
}

export function toUserDto(user: User): UserDto {
  return {
    id: user.id,
    fullName: user.fullName,
    phone: user.phone,
    email: user.email,
    phoneVerified: Boolean(user.phoneVerifiedAt),
    hasPin: Boolean(user.pinHash),
    createdAt: user.createdAt.toISOString(),
  };
}
