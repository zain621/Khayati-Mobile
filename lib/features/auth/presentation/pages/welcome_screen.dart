import 'package:app_mobile/constants/di/dependency_injection.dart';
import 'package:app_mobile/core/locale/locale_controller.dart';
import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_images.dart';
import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/core/routes/routes.dart';
import 'package:app_mobile/core/storage/local/app_settings_prefs.dart';
import 'package:app_mobile/core/widgets/custom_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Premium post-splash / post-onboarding welcome (exact marketing layout):
/// Hero image → Welcome → Login → Continue as Guest → Join as Partner
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const Color _cream = Color(0xFFFDF8F2);
  static const Color _partnerBar = Color(0xFFEFE6DA);
  static const Color _gold = Color(0xFFA68945);

  Future<void> _prepareCustomer() async {
    final prefs = instance<AppSettingsPrefs>();
    await prefs.setAuthAudience('visitor');
    // Customers never keep Urdu.
    if (prefs.getLocale() == 'ur' && Get.isRegistered<LocaleController>()) {
      await Get.find<LocaleController>().changeLanguage('en');
    }
  }

  Future<void> _onLogin() async {
    final prefs = instance<AppSettingsPrefs>();
    await prefs.setGuestMode(false);
    await _prepareCustomer();
    Get.offAllNamed(Routes.loginScreen);
  }

  Future<void> _onContinueAsGuest() async {
    final prefs = instance<AppSettingsPrefs>();
    await prefs.setGuestMode(true);
    await _prepareCustomer();
    Get.offAllNamed(Routes.mainNavigation);
  }

  Future<void> _onJoinAsPartner() async {
    final prefs = instance<AppSettingsPrefs>();
    await prefs.setGuestMode(false);
    await prefs.setAuthAudience('tailor');
    Get.toNamed(Routes.providerRoleSelection);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final topInset = MediaQuery.paddingOf(context).top;
    final heroHeight = size.height * 0.46;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _cream,
        body: Column(
          children: [
            /// ── Hero image with brand overlay ───────────────────────────
            SizedBox(
              height: heroHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(ManagerRadius.r28),
                      bottomRight: Radius.circular(ManagerRadius.r28),
                    ),
                    child: Image.asset(
                      ManagerImages.welcomeHeroLadies,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: heroHeight,
                      alignment: Alignment.center,
                      errorBuilder: (_, __, ___) => Image.asset(
                        ManagerImages.welcomeClothHero,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // Soft dark gradient for logo readability
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(ManagerRadius.r28),
                        bottomRight: Radius.circular(ManagerRadius.r28),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.35),
                          Colors.transparent,
                          Colors.black.withOpacity(0.15),
                        ],
                      ),
                    ),
                  ),
                  // Brand mark
                  Positioned(
                    top: topInset + ManagerHeight.h20,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        CustomSvgImage(
                          path: ManagerImages.logo,
                          height: ManagerHeight.h48,
                          width: ManagerWidth.w100,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: ManagerHeight.h6),
                        Text(
                          'KHAYATI',
                          style: getBoldTextStyle(
                            fontSize: ManagerFontSize.s16,
                            color: const Color(0xFFE8C97A),
                          ),
                        ),
                        SizedBox(height: ManagerHeight.h2),
                        Text(
                          ManagerStrings.welcomeBrandTagline,
                          style: getRegularTextStyle(
                            fontSize: ManagerFontSize.s11,
                            color: ManagerColors.white.withOpacity(0.95),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// ── Welcome copy + actions ──────────────────────────────────
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: ManagerWidth.w28),
                child: Column(
                  children: [
                    SizedBox(height: ManagerHeight.h28),
                    Text(
                      ManagerStrings.welcomeTitle,
                      textAlign: TextAlign.center,
                      style: getBoldTextStyle(
                        fontSize: ManagerFontSize.s26,
                        color: ManagerColors.primaryColor,
                      ),
                    ),
                    SizedBox(height: ManagerHeight.h10),
                    Text(
                      ManagerStrings.welcomeSubtitle,
                      textAlign: TextAlign.center,
                      style: getRegularTextStyle(
                        fontSize: ManagerFontSize.s14,
                        color: ManagerColors.greyWhiteColor,
                      ),
                    ),
                    SizedBox(height: ManagerHeight.h28),
                    SizedBox(
                      width: double.infinity,
                      height: ManagerHeight.h52,
                      child: ElevatedButton(
                        onPressed: _onLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ManagerColors.primaryColor,
                          foregroundColor: ManagerColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(ManagerRadius.r28),
                          ),
                        ),
                        child: Text(
                          ManagerStrings.welcomeLoginButton,
                          style: getBoldTextStyle(
                            fontSize: ManagerFontSize.s16,
                            color: ManagerColors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: ManagerHeight.h16),
                    GestureDetector(
                      onTap: _onContinueAsGuest,
                      child: Text(
                        ManagerStrings.welcomeContinueAsGuest,
                        style: getMediumTextStyle(
                          fontSize: ManagerFontSize.s14,
                          color: _gold,
                        ).copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: _gold,
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),

            /// ── Partner footer ──────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(
                ManagerWidth.w16,
                0,
                ManagerWidth.w16,
                ManagerHeight.h12 + bottomInset,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  ManagerWidth.w16,
                  ManagerHeight.h12,
                  ManagerWidth.w12,
                  ManagerHeight.h12,
                ),
                decoration: BoxDecoration(
                  color: _partnerBar,
                  borderRadius: BorderRadius.circular(ManagerRadius.r18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        ManagerStrings.welcomePartnerPrompt,
                        style: getRegularTextStyle(
                          fontSize: ManagerFontSize.s13,
                          color: ManagerColors.black,
                        ),
                      ),
                    ),
                    SizedBox(width: ManagerWidth.w8),
                    OutlinedButton(
                      onPressed: _onJoinAsPartner,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ManagerColors.primaryColor,
                        side: const BorderSide(
                          color: ManagerColors.primaryColor,
                          width: 1.5,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: ManagerWidth.w14,
                          vertical: ManagerHeight.h10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(ManagerRadius.r12),
                        ),
                      ),
                      child: Text(
                        ManagerStrings.welcomeJoinAsPartner,
                        style: getBoldTextStyle(
                          fontSize: ManagerFontSize.s12,
                          color: ManagerColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
