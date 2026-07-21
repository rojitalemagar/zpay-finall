import 'package:zpay_app/core/session_storage.dart';
import 'package:zpay_app/models/biller.dart';
import 'package:zpay_app/models/rewards_summary.dart';
import 'package:zpay_app/models/user.dart';
import 'package:zpay_app/models/wallet_summary.dart';
import 'package:zpay_app/models/wallet_transaction.dart';
import 'package:zpay_app/services/auth_service.dart';
import 'package:zpay_app/services/bills_service.dart';
import 'package:zpay_app/services/rewards_service.dart';
import 'package:zpay_app/services/transfer_service.dart';
import 'package:zpay_app/services/user_service.dart';
import 'package:zpay_app/services/wallet_service.dart';

/// In-memory session storage so widget tests never hit a platform channel.
class FakeSessionStorage implements SessionStorage {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => _accessToken;

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

/// Single in-memory demo user so the signup -> OTP -> PIN -> dashboard path can be
/// exercised without a real backend.
class FakeAuthService implements AuthService {
  ZPayUser _user = const ZPayUser(
    id: 'test-user',
    fullName: 'Test User',
    phone: '9812345678',
    email: 'test.user@zpay.test',
    phoneVerified: false,
    hasPin: false,
  );

  static const _validCode = '123456';

  @override
  Future<AuthResult> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    _user = ZPayUser(id: 'test-user', fullName: fullName, phone: phone, email: email, phoneVerified: false, hasPin: false);
    return AuthResult(user: _user, accessToken: 'fake-access', refreshToken: 'fake-refresh');
  }

  @override
  Future<AuthResult> login({required String identifier, required String password}) async {
    return AuthResult(user: _user, accessToken: 'fake-access', refreshToken: 'fake-refresh');
  }

  @override
  Future<AuthResult> refresh(String refreshToken) async {
    return AuthResult(user: _user, accessToken: 'fake-access', refreshToken: 'fake-refresh');
  }

  @override
  Future<void> logout(String refreshToken) async {}

  @override
  Future<void> setPin(String pin) async {
    _user = _user.copyWith(hasPin: true);
  }

  @override
  Future<String?> sendOtp() async => _validCode;

  @override
  Future<void> verifyOtp(String code) async {
    if (code != _validCode) throw Exception('Invalid code');
    _user = _user.copyWith(phoneVerified: true);
  }
}

class FakeWalletService implements WalletService {
  @override
  Future<WalletSummary> getSummary() async => const WalletSummary(balanceNpr: 12500, spendingThisMonthNpr: 0);

  @override
  Future<TransactionPage> listTransactions({String? cursor, int limit = 20, TransactionType? type, String? search}) async {
    return const TransactionPage(items: [], nextCursor: null);
  }

  @override
  Future<WalletTransaction> topup({required int amountNpr, required String source, required String pin}) async {
    return WalletTransaction(
      id: 'tx-1',
      type: TransactionType.topup,
      amountNpr: amountNpr,
      counterpart: source,
      reference: 'ZPTEST0001',
      note: null,
      createdAt: DateTime.now(),
    );
  }
}

class FakeTransferService implements TransferService {
  @override
  Future<RecipientPreview> lookupRecipient(String phone) async {
    return RecipientPreview(fullName: 'Demo Friend', phone: phone);
  }

  @override
  Future<WalletTransaction> sendMoney({
    required String recipientPhone,
    required int amountNpr,
    String? note,
    required String pin,
  }) async {
    return WalletTransaction(
      id: 'tx-2',
      type: TransactionType.transferOut,
      amountNpr: amountNpr,
      counterpart: recipientPhone,
      reference: 'ZPTEST0002',
      note: note,
      createdAt: DateTime.now(),
    );
  }
}

class FakeBillsService implements BillsService {
  @override
  Future<List<Biller>> listBillers() async => const [Biller(id: 'b1', name: 'Electricity', category: 'Utilities', icon: 'bolt')];

  @override
  Future<BillDue> lookupDue({required String billerId, required String customerId}) async {
    return BillDue(
      biller: const Biller(id: 'b1', name: 'Electricity', category: 'Utilities', icon: 'bolt'),
      customerId: customerId,
      dueAmountNpr: 1250,
      dueDate: DateTime.now(),
    );
  }

  @override
  Future<WalletTransaction> payBill({
    required String billerId,
    required String customerId,
    required int amountNpr,
    required String pin,
  }) async {
    return WalletTransaction(
      id: 'tx-3',
      type: TransactionType.billPayment,
      amountNpr: amountNpr,
      counterpart: 'Electricity',
      reference: 'ZPTEST0003',
      note: customerId,
      createdAt: DateTime.now(),
    );
  }
}

class FakeRewardsService implements RewardsService {
  @override
  Future<RewardsSummary> getSummary() async => const RewardsSummary(points: 0, challenges: [], achievements: []);
}

class FakeUserService implements UserService {
  @override
  Future<ZPayUser> getMe() async => const ZPayUser(
    id: 'test-user',
    fullName: 'Test User',
    phone: '9812345678',
    email: 'test.user@zpay.test',
    phoneVerified: true,
    hasPin: true,
  );

  @override
  Future<ZPayUser> updateMe({String? fullName}) => getMe();
}
