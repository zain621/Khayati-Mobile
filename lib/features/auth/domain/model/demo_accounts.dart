/// Status-check access accounts (3 roles).
/// Must stay in sync with `Khayati-backend/src/constants/demo.constants.ts`.
class DemoAccount {
  const DemoAccount({
    required this.role,
    required this.fullName,
    required this.dialCode,
    required this.nationalNumber,
    required this.e164Phone,
    this.legacyPhones = const [],
  });

  final String role;
  final String fullName;
  final String dialCode;
  final String nationalNumber;
  final String e164Phone;

  /// Older seed / regional phones that should resolve to [e164Phone].
  final List<String> legacyPhones;
}

class DemoAccounts {
  const DemoAccounts._();

  /// Hardcoded OTP removed — codes are delivered by Twilio SMS.
  static const String password = 'Access@123';
  static const String couponCode = 'KHAYATI10';

  static const DemoAccount customer = DemoAccount(
    role: 'user',
    fullName: 'Access Customer',
    dialCode: '+971',
    nationalNumber: '0000971',
    e164Phone: '9710000971',
    legacyPhones: ['923000000001', '970500000004', '3000000001'],
  );

  static const DemoAccount independentTailor = DemoAccount(
    role: 'independent_tailor',
    fullName: 'Access Tailor',
    dialCode: '+971',
    nationalNumber: '0000972',
    e164Phone: '9710000972',
    legacyPhones: ['923000000002', '970500000002', '3000000002'],
  );

  static const DemoAccount shopOwner = DemoAccount(
    role: 'shop_owner',
    fullName: 'Access Shop',
    dialCode: '+971',
    nationalNumber: '0000973',
    e164Phone: '9710000973',
    legacyPhones: ['923000000003', '970500000001', '3000000003'],
  );

  static const List<DemoAccount> all = [
    customer,
    independentTailor,
    shopOwner,
  ];

  static String _digits(String? phone) =>
      (phone ?? '').replaceAll(RegExp(r'\D'), '');

  static bool isDemoPhone(String? phone) {
    if (phone == null || phone.isEmpty) return false;
    return resolveCanonicalPhone(phone) != null;
  }

  /// Maps any demo / legacy phone to the canonical UAE E.164 used in the DB.
  static String? resolveCanonicalPhone(String? phone) {
    final digits = _digits(phone);
    if (digits.isEmpty) return null;

    for (final account in all) {
      if (digits == account.e164Phone ||
          digits == account.nationalNumber ||
          digits.endsWith(account.nationalNumber) ||
          digits.endsWith(account.e164Phone)) {
        return account.e164Phone;
      }
      for (final legacy in account.legacyPhones) {
        if (digits == legacy || digits.endsWith(legacy)) {
          return account.e164Phone;
        }
      }
    }
    return null;
  }
}
