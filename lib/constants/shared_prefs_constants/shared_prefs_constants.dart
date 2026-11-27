class SharedPrefsConstants {
  static const String locale = "locale";
  static const String outBoardingViewed = "prefKeyLocale";
  static const String isLoggedIn = "isLoggedIn";
  static const String token = "token";
  static const String userId = "userId";
  static const String userFullName = "userFullName";
  static const String userRole = "userRole";
  static const String userPhone = "userPhone";
  static const String userImage = "userImage";
  static const String shopName  = "shopName";
  static const String shopLogo  = "shopLogo";

  /// Pre-login audience: `visitor` (customer) or `tailor` (provider).
  static const String authAudience = "authAudience";

  /// Guest browse mode (customer app without login).
  static const String isGuest = "isGuest";

  /// Preferred provider role index chosen on partner role selection (0/1/2).
  static const String preferredProviderRoleIndex = "preferredProviderRoleIndex";
}