import { Router } from 'express';
import { validate } from '../../middleware/validate';
import { requireAuth } from '../../middleware/auth';
import { authRateLimiter } from '../../middleware/rateLimiter';
import {
  loginSchema,
  logoutSchema,
  refreshSchema,
  registerSchema,
  setPinSchema,
  verifyOtpSchema,
} from './auth.schemas';
import {
  loginHandler,
  logoutHandler,
  refreshHandler,
  registerHandler,
  sendOtpHandler,
  setPinHandler,
  verifyOtpHandler,
} from './auth.controller';

export const authRouter = Router();

authRouter.post('/register', authRateLimiter, validate({ body: registerSchema }), registerHandler);
authRouter.post('/login', authRateLimiter, validate({ body: loginSchema }), loginHandler);
authRouter.post('/refresh', authRateLimiter, validate({ body: refreshSchema }), refreshHandler);
authRouter.post('/logout', validate({ body: logoutSchema }), logoutHandler);
authRouter.post('/pin', requireAuth, validate({ body: setPinSchema }), setPinHandler);
authRouter.post('/otp/send', requireAuth, authRateLimiter, sendOtpHandler);
authRouter.post('/otp/verify', requireAuth, authRateLimiter, validate({ body: verifyOtpSchema }), verifyOtpHandler);
