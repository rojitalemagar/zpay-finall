import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import compression from 'compression';
import pinoHttp from 'pino-http';
import { env } from './config/env';
import { logger } from './utils/logger';
import packageJson from '../package.json';
import { apiRateLimiter } from './middleware/rateLimiter';
import { attachRequestId, genReqId } from './middleware/requestId';
import { errorHandler, notFoundHandler } from './middleware/errorHandler';
import { authRouter } from './modules/auth/auth.routes';
import { walletRouter } from './modules/wallet/wallet.routes';
import { transferRouter } from './modules/transfers/transfer.routes';
import { billRouter } from './modules/bills/bill.routes';
import { rewardsRouter } from './modules/rewards/rewards.routes';
import { userRouter } from './modules/users/user.routes';

export function createApp() {
  const app = express();

  app.disable('x-powered-by');
  app.set('trust proxy', 1);

  app.use(helmet());
  app.use(compression());
  app.use(
    cors({
      origin: env.corsOrigins.length > 0 ? env.corsOrigins : true,
      credentials: true,
    }),
  );
  app.use(express.json({ limit: '100kb' }));
  app.use(pinoHttp({ logger, autoLogging: env.NODE_ENV !== 'test', genReqId }));
  app.use(attachRequestId);
  app.use(apiRateLimiter);

  app.get('/health', (_req, res) => {
    res.status(200).json({ status: 'ok', timestamp: new Date().toISOString() });
  });

  const v1 = express.Router();
  v1.get('/version', (_req, res) => {
    res.status(200).json({ name: packageJson.name, version: packageJson.version });
  });
  v1.use('/auth', authRouter);
  v1.use('/wallet', walletRouter);
  v1.use('/transfers', transferRouter);
  v1.use('/bills', billRouter);
  v1.use('/rewards', rewardsRouter);
  v1.use('/users', userRouter);
  app.use('/api/v1', v1);

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
