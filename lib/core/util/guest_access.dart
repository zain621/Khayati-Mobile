import 'package:app_mobile/constants/di/dependency_injection.dart';
import 'package:app_mobile/core/routes/routes.dart';
import 'package:app_mobile/core/storage/local/app_settings_prefs.dart';
import 'package:app_mobile/core/widgets/guest_auth_prompt.dart';
import 'package:get/get.dart';

/// Helpers for guest browse mode (no login).
class GuestAccess {
  GuestAccess._();

  static AppSettingsPrefs get _prefs => instance<AppSettingsPrefs>();

  static bool get isLoggedIn => _prefs.getUserLoggedIn();

  static bool get isGuest => _prefs.isGuestMode() && !isLoggedIn;

  /// Returns `true` when the user may continue with a protected action.
  /// Otherwise shows Sign In / Sign Up prompt and returns `false`.
  static Future<bool> ensureAuthenticated({String? message}) async {
    if (isLoggedIn) return true;
    await GuestAuthPrompt.show(message: message);
    return false;
  }

  /// Leave guest mode and open customer Sign Up directly (no popup).
  static Future<void> goToSignUp() async {
    await _prefs.setGuestMode(false);
    await _prefs.setAuthAudience('visitor');
    Get.toNamed(Routes.customerRegister);
  }

  /// Leave guest mode and open Login directly (no popup).
  static Future<void> goToSignIn() async {
    await _prefs.setGuestMode(false);
    await _prefs.setAuthAudience('visitor');
    Get.toNamed(Routes.loginScreen);
  }
}
