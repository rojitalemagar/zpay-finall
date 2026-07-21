import { prisma } from '../../lib/prisma';
import { env } from '../../config/env';
import { ApiError } from '../../utils/ApiError';
import { signAccessToken, refreshTokenExpiry } from '../../utils/jwt';
import { hashSecret, compareSecret, hmac256, randomToken, generateOtpCode } from '../../utils/password';
import { logger } from '../../utils/logger';
import { toUserDto, type UserDto } from '../users/user.dto';
import type { LoginInput, RegisterInput } from './auth.schemas';

const OTP_TTL_MINUTES = 10;
const ACCESS_TOKEN_TTL_SECONDS = 15 * 60;

export interface TokenPair {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
}

export interface AuthResult {
  user: UserDto;
  tokens: TokenPair;
}

async function issueTokenPair(userId: string): Promise<TokenPair> {
  const accessToken = signAccessToken(userId);
  const refreshToken = randomToken();
  const tokenHash = hmac256(refreshToken, env.JWT_REFRESH_SECRET);

  await prisma.refreshToken.create({
    data: { userId, tokenHash, expiresAt: refreshTokenExpiry() },
  });

  return { accessToken, refreshToken, expiresIn: ACCESS_TOKEN_TTL_SECONDS };
}

async function issueOtp(userId: string): Promise<string> {
  const code = generateOtpCode();
  const codeHash = hmac256(code, env.JWT_ACCESS_SECRET);
  const expiresAt = new Date(Date.now() + OTP_TTL_MINUTES * 60 * 1000);

  await prisma.otp.create({
    data: { userId, purpose: 'PHONE_VERIFICATION', codeHash, expiresAt },
  });

  // No SMS/email provider is configured for this project (see README). In a real
  // deployment this would call a provider like Twilio; here it goes to the server log
  // so the flow can be exercised end-to-end in dev.
  logger.info({ userId, code }, 'OTP generated (dev stand-in for SMS delivery)');
  return code;
}

export async function register(input: RegisterInput, ip: string | undefined): Promise<AuthResult> {
  const existing = await prisma.user.findFirst({
    where: { OR: [{ phone: input.phone }, { email: input.email }] },
  });
  if (existing) {
    throw ApiError.conflict('An account with this phone number or email already exists');
  }

  const passwordHash = await hashSecret(input.password);

  const user = await prisma.user.create({
    data: {
      fullName: input.fullName,
      phone: input.phone,
      email: input.email,
      passwordHash,
      lastLoginAt: new Date(),
      lastLoginIp: ip,
      wallet: { create: { balanceNpr: 0 } },
    },
  });

  // The OTP screen triggers POST /auth/otp/send itself once it mounts (and again on
  // "Resend Code"), so registration doesn't need to issue one up front.
  const tokens = await issueTokenPair(user.id);

  return { user: toUserDto(user), tokens };
}

export async function login(input: LoginInput, ip: string | undefined): Promise<AuthResult> {
  const identifier = input.identifier.trim().toLowerCase();
  const user = await prisma.user.findFirst({
    where: { OR: [{ phone: input.identifier.trim() }, { email: identifier }] },
  });

  if (!user || !(await compareSecret(input.password, user.passwordHash))) {
    throw ApiError.unauthorized('Incorrect phone/email or password');
  }

  await prisma.user.update({
    where: { id: user.id },
    data: { lastLoginAt: new Date(), lastLoginIp: ip },
  });

  const tokens = await issueTokenPair(user.id);
  return { user: toUserDto(user), tokens };
}

export async function refresh(refreshToken: string): Promise<AuthResult> {
  const tokenHash = hmac256(refreshToken, env.JWT_REFRESH_SECRET);
  const stored = await prisma.refreshToken.findUnique({ where: { tokenHash } });

  if (!stored || stored.revokedAt || stored.expiresAt < new Date()) {
    throw ApiError.unauthorized('Session expired, please sign in again');
  }

  const user = await prisma.user.findUnique({ where: { id: stored.userId } });
  if (!user) {
    throw ApiError.unauthorized('Session expired, please sign in again');
  }

  await prisma.refreshToken.update({
    where: { id: stored.id },
    data: { revokedAt: new Date() },
  });

  const tokens = await issueTokenPair(user.id);
  return { user: toUserDto(user), tokens };
}

export async function logout(refreshToken: string): Promise<void> {
  const tokenHash = hmac256(refreshToken, env.JWT_REFRESH_SECRET);
  await prisma.refreshToken.updateMany({
    where: { tokenHash, revokedAt: null },
    data: { revokedAt: new Date() },
  });
}

export async function setPin(userId: string, pin: string): Promise<void> {
  const pinHash = await hashSecret(pin);
  await prisma.user.update({ where: { id: userId }, data: { pinHash } });
}

export async function verifyUserPin(userId: string, pin: string): Promise<void> {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user?.pinHash) {
    throw ApiError.badRequest('Set up your ZPay PIN first');
  }
  const valid = await compareSecret(pin, user.pinHash);
  if (!valid) {
    throw ApiError.forbidden('Incorrect PIN');
  }
}

/** Returns the generated code only so tests can assert the full flow without log-scraping. */
export async function sendOtp(userId: string): Promise<string | null> {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) {
    throw ApiError.notFound('User not found');
  }
  if (user.phoneVerifiedAt) {
    return null;
  }
  return issueOtp(userId);
}

export async function verifyOtp(userId: string, code: string): Promise<void> {
  const codeHash = hmac256(code, env.JWT_ACCESS_SECRET);
  const otp = await prisma.otp.findFirst({
    where: { userId, purpose: 'PHONE_VERIFICATION', consumedAt: null },
    orderBy: { createdAt: 'desc' },
  });

  if (!otp || otp.expiresAt < new Date() || otp.codeHash !== codeHash) {
    throw ApiError.badRequest('Invalid or expired code');
  }

  await prisma.$transaction([
    prisma.otp.update({ where: { id: otp.id }, data: { consumedAt: new Date() } }),
    prisma.user.update({ where: { id: userId }, data: { phoneVerifiedAt: new Date() } }),
  ]);
}
