import { prisma } from '../../lib/prisma';
import { ApiError } from '../../utils/ApiError';
import { verifyUserPin } from '../auth/auth.service';
import { creditWallet, debitWalletIfSufficient } from '../wallet/ledger';
import { toTransactionDto, type TransactionDto } from '../wallet/wallet.dto';
import type { SendMoneyInput } from './transfer.schemas';

export async function sendMoney(senderId: string, input: SendMoneyInput): Promise<TransactionDto> {
  await verifyUserPin(senderId, input.pin);

  const [sender, recipient] = await Promise.all([
    prisma.user.findUnique({ where: { id: senderId }, include: { wallet: true } }),
    prisma.user.findUnique({ where: { phone: input.recipientPhone }, include: { wallet: true } }),
  ]);

  if (!sender?.wallet) {
    throw ApiError.notFound('Wallet not found');
  }
  if (!recipient?.wallet) {
    throw ApiError.notFound('No ZPay user found with that phone number');
  }
  if (recipient.id === senderId) {
    throw ApiError.badRequest('You cannot send money to yourself');
  }

  const senderTransaction = await prisma.$transaction(async (tx) => {
    const debit = await debitWalletIfSufficient(
      tx,
      sender.wallet!.id,
      input.amountNpr,
      'TRANSFER_OUT',
      recipient.fullName,
      input.note,
    );
    await creditWallet(tx, recipient.wallet!.id, input.amountNpr, 'TRANSFER_IN', sender.fullName, input.note);
    return debit;
  });

  return toTransactionDto(senderTransaction);
}
