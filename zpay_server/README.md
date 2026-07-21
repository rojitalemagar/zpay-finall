# ZPay Server

REST API for the ZPay digital wallet: auth, wallet, transfers, bill payments, rewards.

## Stack

Express + TypeScript, Prisma (SQLite in dev, Postgres-ready), Zod for request
validation, JWT access/refresh tokens, Jest + Supertest for tests.

## Setup

```bash
npm install
cp .env.example .env        # then fill in real secrets for anything beyond local dev
npm run prisma:migrate
npm run prisma:seed         # optional: seeds demo billers + a demo user
npm run dev
```

The server listens on `PORT` from `.env` (this project's `.env` uses `4010`;
`4000` is the schema default if `PORT` is unset).

## Scripts

| Script | Purpose |
| --- | --- |
| `npm run dev` | Run with hot reload (`ts-node-dev`) |
| `npm run build` / `npm start` | Compile to `dist/` and run the compiled server |
| `npm test` | Run the Jest test suite against a throwaway SQLite test DB |
| `npm run lint` | Type-check only (`tsc --noEmit`) |
| `npm run prisma:migrate` | Apply Prisma migrations |
| `npm run prisma:seed` | Seed demo billers and users |

## API overview

All routes are mounted under `/api/v1`, plus an unauthenticated `GET /health`
and `GET /api/v1/version`. Every authenticated route requires
`Authorization: Bearer <accessToken>`.

- **Auth** (`/auth`): register, login, refresh, logout, set PIN, send/verify OTP.
- **Users** (`/users`): `GET /me`, `PATCH /me`, `GET /lookup?phone=`.
- **Wallet** (`/wallet`): balance summary, paginated transaction list
  (with `type`/`search`/`cursor` filters), `GET /transactions/:id`, top-up.
- **Transfers** (`/transfers`): send money to another ZPay user by phone.
- **Bills** (`/bills`): list billers, look up a due amount, pay a bill.
- **Rewards** (`/rewards`): points, challenges, achievements summary.

## Hardening notes

- **Rate limiting** is tiered: a loose general limit (`apiRateLimiter`,
  120 req/min) covers normal traffic, a tighter `authRateLimiter`
  (20 req/15min) covers register/login/refresh/OTP, and a
  `sensitiveActionRateLimiter` (30 req/15min) covers the three
  money-movement endpoints (transfer, bill pay, wallet top-up) specifically.
- **Request tracing**: every request gets an `X-Request-Id` (reused from the
  client if supplied, otherwise generated), echoed on the response and
  included on every error body, so a user-reported failure can be matched to
  a specific log line.
- **Log redaction**: `Authorization` headers and cookies are redacted before
  they reach the log output, since pino-http's default request serializer
  otherwise logs headers verbatim.
- **Graceful shutdown**: `SIGTERM`/`SIGINT` stop new connections, let
  in-flight requests finish, then disconnect Prisma before exiting.
- Responses are gzip/brotli-compressed via `compression`.
