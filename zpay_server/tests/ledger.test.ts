import { prisma } from '../src/lib/prisma';
import { creditWallet, debitWalletIfSufficient, generateReference, getWalletOrThrow } from '../src/modules/wallet/ledger';
import { registerUser } from './helpers';

async function createWallet() {
  const { body } = await registerUser();
  const wallet = await getWalletOrThrow(body.user.id);
  return wallet;
}

describe('wallet ledger', () => {
  it('generates unique, prefixed references', () => {
    const a = generateReference();
    const b = generateReference();
    expect(a).toMatch(/^ZP[A-Z0-9]+$/);
    expect(a).not.toBe(b);
  });

  it('throws when a wallet does not exist for a user id', async () => {
    await expect(getWalletOrThrow('not-a-real-user-id')).rejects.toThrow('Wallet not found');
  });

  it('credits a wallet and records a transaction', async () => {
    const wallet = await createWallet();

    const transaction = await prisma.$transaction((tx) => creditWallet(tx, wallet.id, 500, 'TOPUP', 'Bank Account'));

    const updated = await prisma.wallet.findUniqueOrThrow({ where: { id: wallet.id } });
    expect(updated.balanceNpr).toBe(500);
    expect(transaction.amountNpr).toBe(500);
    expect(transaction.type).toBe('TOPUP');
  });

  it('debits a wallet only when the balance is sufficient', async () => {
    const wallet = await createWallet();
    await prisma.$transaction((tx) => creditWallet(tx, wallet.id, 200, 'TOPUP', 'Bank Account'));

    await expect(
      prisma.$transaction((tx) => debitWalletIfSufficient(tx, wallet.id, 201, 'TRANSFER_OUT', '9800000000')),
    ).rejects.toThrow('Insufficient wallet balance');

    const afterFailedDebit = await prisma.wallet.findUniqueOrThrow({ where: { id: wallet.id } });
    expect(afterFailedDebit.balanceNpr).toBe(200);

    await prisma.$transaction((tx) => debitWalletIfSufficient(tx, wallet.id, 200, 'TRANSFER_OUT', '9800000000'));
    const afterDebit = await prisma.wallet.findUniqueOrThrow({ where: { id: wallet.id } });
    expect(afterDebit.balanceNpr).toBe(0);
  });

  it('never lets concurrent debits push the balance negative', async () => {
    const wallet = await createWallet();
    await prisma.$transaction((tx) => creditWallet(tx, wallet.id, 100, 'TOPUP', 'Bank Account'));

    const results = await Promise.allSettled([
      prisma.$transaction((tx) => debitWalletIfSufficient(tx, wallet.id, 100, 'TRANSFER_OUT', '9800000000')),
      prisma.$transaction((tx) => debitWalletIfSufficient(tx, wallet.id, 100, 'TRANSFER_OUT', '9800000001')),
    ]);

    const succeeded = results.filter((r) => r.status === 'fulfilled');
    const failed = results.filter((r) => r.status === 'rejected');
    expect(succeeded).toHaveLength(1);
    expect(failed).toHaveLength(1);

    const finalWallet = await prisma.wallet.findUniqueOrThrow({ where: { id: wallet.id } });
    expect(finalWallet.balanceNpr).toBe(0);
  });
});
