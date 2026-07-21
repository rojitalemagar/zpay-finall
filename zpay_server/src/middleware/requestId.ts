import { randomUUID } from 'node:crypto';
import type { NextFunction, Request, Response } from 'express';

/** Reuses a client-supplied X-Request-Id (for tracing across services) or mints one. */
export function genReqId(req: Request): string {
  const incoming = req.headers['x-request-id'];
  if (typeof incoming === 'string' && incoming.trim().length > 0) {
    return incoming;
  }
  return randomUUID();
}

/** Echoes the id pino-http already assigned to req.id back on the response. */
export function attachRequestId(req: Request, res: Response, next: NextFunction) {
  res.setHeader('X-Request-Id', String(req.id));
  next();
}
