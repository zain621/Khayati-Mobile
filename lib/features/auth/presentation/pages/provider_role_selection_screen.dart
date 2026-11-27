import 'package:app_mobile/constants/di/dependency_injection.dart';
import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_icons.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/core/routes/routes.dart';
import 'package:app_mobile/core/storage/local/app_settings_prefs.dart';
import 'package:app_mobile/core/widgets/app_safe_area.dart';
import 'package:app_mobile/core/widgets/language_switcher_button.dart';
import 'package:app_mobile/features/auth/presentation/pages/users_register/provider_register/widgets/provider_role_card.dart';
import 'package:app_mobile/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Standalone 3-kind tailor selection before partner login/register.
/// Each card has its own Sign Up / Sign In actions.
class ProviderRoleSelectionScreen extends StatelessWidget {
  const ProviderRoleSelectionScreen({super.key});

  Future<void> _prepareRole(int roleIndex) async {
    final prefs = instance<AppSettingsPrefs>();
    await prefs.setAuthAudience('tailor');
    await prefs.setGuestMode(false);
    await prefs.setPreferredProviderRoleIndex(roleIndex);
  }

  Future<void> _onSignUp(int roleIndex) async {
    await _prepareRole(roleIndex);
    // Keep stack so register back returns here (not a black empty route).
    Get.toNamed(
      Routes.providerRegister,
      arguments: {'preselectedRole': roleIndex},
    );
  }

  Future<void> _onSignIn(int roleIndex) async {
    await _prepareRole(roleIndex);
    Get.toNamed(
      Routes.loginScreen,
      arguments: {'preselectedRole': roleIndex},
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: AppSafeArea(
        child: Scaffold(
          backgroundColor: ManagerColors.white,
          body: Stack(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: ManagerWidth.w24),
                child: Column(
                  children: [
                    SizedBox(height: ManagerHeight.h52),
                    Row(
                      children: [
                        AuthBackButton(
                          fallbackRoute: Routes.welcomeScreen,
                          onTap: () => AuthBackButton.safeBack(
                            context: context,
                            fallbackRoute: Routes.welcomeScreen,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            ManagerStrings.welcomePartnerRoleTitle,
                            textAlign: TextAlign.center,
                            style: getBoldTextStyle(
                              fontSize: ManagerFontSize.s16,
                              color: ManagerColors.primaryColor,
                            ),
                          ),
                        ),
                        SizedBox(width: ManagerWidth.w40),
                      ],
                    ),
                    SizedBox(height: ManagerHeight.h8),
                    Text(
                      ManagerStrings.welcomePartnerRoleSubtitle,
                      textAlign: TextAlign.center,
                      style: getRegularTextStyle(
                        fontSize: ManagerFontSize.s13,
                        color: ManagerColors.greyWhiteColor,
                      ),
                    ),
                    SizedBox(height: ManagerHeight.h20),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            ProviderRoleCard(
                              svgIconPath: ManagerIcons.independentTailorIcon,
                              title:
                                  ManagerStrings.providerRoleIndependentTitle,
                              subtitle: ManagerStrings
                                  .providerRoleIndependentSubTitle,
                              tags: [
                                ManagerStrings.providerRoleIndependentTag1,
                                ManagerStrings.providerRoleIndependentTag2,
                              ],
                              isSelected: false,
                              onTap: () {},
                              onSignUp: () => _onSignUp(0),
                              onSignIn: () => _onSignIn(0),
                            ),
                            SizedBox(height: ManagerHeight.h12),
                            ProviderRoleCard(
                              svgIconPath: ManagerIcons.storeIcon,
                              title: ManagerStrings.providerRoleShopTitle,
                              subtitle: ManagerStrings.providerRoleShopSubTitle,
                              tags: [
                                ManagerStrings.providerRoleShopTag1,
                                ManagerStrings.providerRoleShopTag2,
                              ],
                              isSelected: false,
                              onTap: () {},
                              onSignUp: () => _onSignUp(1),
                              onSignIn: () => _onSignIn(1),
                            ),
                            SizedBox(height: ManagerHeight.h12),
                            ProviderRoleCard(
                              svgIconPath: ManagerIcons.fullTailorIcon,
                              title: ManagerStrings
                                  .providerRoleComprehensiveTitle,
                              subtitle: ManagerStrings
                                  .providerRoleComprehensiveSubTitle,
                              tags: [
                                ManagerStrings.providerRoleComprehensiveTag1,
                                ManagerStrings.providerRoleComprehensiveTag2,
                              ],
                              isSelected: false,
                              onTap: () {},
                              onSignUp: () => _onSignUp(2),
                              onSignIn: () => _onSignIn(2),
                            ),
                            SizedBox(height: ManagerHeight.h24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + 8,
                right: 8,
                child: const LanguageSwitcherButton(
                  mode: LanguageSwitcherMode.tailor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
