/// Phone number of the seeded "ABC Store" demo merchant account (see
/// zpay_server/prisma/seed.ts). Scan-to-pay has no dedicated merchant/QR backend
/// module in scope, so it sends a real transfer to this account instead of faking
/// a payment -- scanning the demo QR frame or entering a merchant ID resolves here.
const String demoMerchantPhone = '9700000001';

const List<String> topupSources = ['Bank Account', 'Debit / Credit Card', 'ConnectIPS'];
