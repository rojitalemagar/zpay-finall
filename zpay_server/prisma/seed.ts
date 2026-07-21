import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

const SALT_ROUNDS = 12;
const DEMO_PASSWORD = 'Zpay@1234';
const DEMO_PIN = '1234';

async function main() {
  const passwordHash = await bcrypt.hash(DEMO_PASSWORD, SALT_ROUNDS);
  const pinHash = await bcrypt.hash(DEMO_PIN, SALT_ROUNDS);

  const billers = await Promise.all(
    [
      { name: 'Electricity', category: 'Utilities', icon: 'bolt' },
      { name: 'Internet', category: 'Utilities', icon: 'router' },
      { name: 'Water', category: 'Utilities', icon: 'water_drop' },
      { name: 'TV', category: 'Entertainment', icon: 'live_tv' },
      { name: 'School / College Fee', category: 'Education', icon: 'school' },
    ].map((biller) =>
      prisma.biller.upsert({ where: { name: biller.name }, update: {}, create: biller }),
    ),
  );

  const demoUsers = [
    { fullName: 'Aayush Shrestha', phone: '9812345678', email: 'aayush@zpay.test', balanceNpr: 12_500 },
    { fullName: 'Sumishita Karki', phone: '9845112233', email: 'sumishita@zpay.test', balanceNpr: 5_280 },
    { fullName: 'Rojit Ale Magar', phone: '9800112244', email: 'rojit@zpay.test', balanceNpr: 2_000 },
    // Scan-to-pay in the app sends a real transfer to this seeded merchant account
    // (see zpay_app/lib/core/constants.dart) since there's no separate merchant/QR
    // module in scope -- it reuses the same real transfer ledger as person-to-person.
    { fullName: 'ABC Store', phone: '9700000001', email: 'abcstore@zpay.test', balanceNpr: 0 },
  ];

  for (const demo of demoUsers) {
    const user = await prisma.user.upsert({
      where: { phone: demo.phone },
      update: {},
      create: {
        fullName: demo.fullName,
        phone: demo.phone,
        email: demo.email,
        passwordHash,
        pinHash,
        phoneVerifiedAt: new Date(),
        wallet: { create: { balanceNpr: demo.balanceNpr } },
      },
      include: { wallet: true },
    });

    if (user.fullName === 'Aayush Shrestha') {
      const wallet = user.wallet ?? (await prisma.wallet.findUnique({ where: { userId: user.id } }));
      if (wallet) {
        const existing = await prisma.transaction.count({ where: { walletId: wallet.id } });
        if (existing === 0) {
          await prisma.transaction.createMany({
            data: [
              {
                walletId: wallet.id,
                type: 'BILL_PAYMENT',
                amountNpr: 450,
                counterpart: 'Coffee Shop',
                reference: 'ZPSEED0001',
                note: 'Morning coffee',
              },
              {
                walletId: wallet.id,
                type: 'TOPUP',
                amountNpr: 100,
                counterpart: 'Bank Account',
                reference: 'ZPSEED0002',
              },
              {
                walletId: wallet.id,
                type: 'TRANSFER_IN',
                amountNpr: 2_000,
                counterpart: 'Sumishita Karki',
                reference: 'ZPSEED0003',
                note: 'Lunch payment',
              },
              {
                walletId: wallet.id,
                type: 'BILL_PAYMENT',
                amountNpr: 1_250,
                counterpart: 'Electricity',
                reference: 'ZPSEED0004',
              },
            ],
          });
        }
      }
    }
  }

  // eslint-disable-next-line no-console
  console.log(`Seeded ${billers.length} billers and ${demoUsers.length} demo users.`);
  // eslint-disable-next-line no-console
  console.log(`Demo login: phone ${demoUsers[0]!.phone} / password ${DEMO_PASSWORD} / PIN ${DEMO_PIN}`);
}

main()
  .catch((err) => {
    // eslint-disable-next-line no-console
    console.error(err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
