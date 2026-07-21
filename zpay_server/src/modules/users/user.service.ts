import { prisma } from '../../lib/prisma';
import { ApiError } from '../../utils/ApiError';
import { toUserDto, type UserDto } from './user.dto';

export interface RecipientPreview {
  fullName: string;
  phone: string;
}

export async function lookupByPhone(phone: string, requesterId: string): Promise<RecipientPreview> {
  const user = await prisma.user.findUnique({ where: { phone } });
  if (!user) {
    throw ApiError.notFound('No ZPay user found with that phone number');
  }
  if (user.id === requesterId) {
    throw ApiError.badRequest('You cannot send money to yourself');
  }
  return { fullName: user.fullName, phone: user.phone };
}

export async function getMe(userId: string): Promise<UserDto> {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) {
    throw ApiError.notFound('User not found');
  }
  return toUserDto(user);
}

export async function updateMe(userId: string, input: { fullName?: string }): Promise<UserDto> {
  const user = await prisma.user.update({ where: { id: userId }, data: input });
  return toUserDto(user);
}
