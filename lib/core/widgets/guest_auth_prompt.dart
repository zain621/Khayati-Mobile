import 'package:app_mobile/constants/di/dependency_injection.dart';
import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/core/routes/routes.dart';
import 'package:app_mobile/core/storage/local/app_settings_prefs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Bottom prompt shown when a guest tries to add to cart / purchase.
/// Offers Sign In and Sign Up actions.
class GuestAuthPrompt {
  GuestAuthPrompt._();

  static bool _isShowing = false;

  static Future<void> show({String? message}) async {
    if (_isShowing) return;
    _isShowing = true;

    try {
      await Get.bottomSheet(
        SafeArea(
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              ManagerWidth.w20,
              ManagerHeight.h18,
              ManagerWidth.w20,
              ManagerHeight.h16,
            ),
            decoration: BoxDecoration(
              color: ManagerColors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(ManagerRadius.r20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 18,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: ManagerWidth.w40,
                  height: ManagerHeight.h4,
                  decoration: BoxDecoration(
                    color: ManagerColors.greyWhiteColor.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(ManagerRadius.r4),
                  ),
                ),
                SizedBox(height: ManagerHeight.h16),
                Icon(
                  Icons.lock_outline_rounded,
                  color: ManagerColors.primaryColor,
                  size: ManagerWidth.w32,
                ),
                SizedBox(height: ManagerHeight.h10),
                Text(
                  ManagerStrings.guestAuthRequiredTitle,
                  textAlign: TextAlign.center,
                  style: getBoldTextStyle(
                    fontSize: ManagerFontSize.s16,
                    color: ManagerColors.primaryColor,
                  ),
                ),
                SizedBox(height: ManagerHeight.h8),
                Text(
                  message ?? ManagerStrings.guestAuthRequiredMessage,
                  textAlign: TextAlign.center,
                  style: getRegularTextStyle(
                    fontSize: ManagerFontSize.s13,
                    color: ManagerColors.greyWhiteColor,
                  ),
                ),
                SizedBox(height: ManagerHeight.h20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Get.back();
                          final prefs = instance<AppSettingsPrefs>();
                          await prefs.setGuestMode(false);
                          await prefs.setAuthAudience('visitor');
                          Get.toNamed(Routes.customerRegister);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ManagerColors.primaryColor,
                          side: const BorderSide(
                            color: ManagerColors.primaryColor,
                            width: 1.4,
                          ),
                          minimumSize: Size(0, ManagerHeight.h46),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(ManagerRadius.r10),
                          ),
                        ),
                        child: Text(
                          ManagerStrings.guestAuthSignUp,
                          style: getBoldTextStyle(
                            fontSize: ManagerFontSize.s14,
                            color: ManagerColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: ManagerWidth.w12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Get.back();
                          final prefs = instance<AppSettingsPrefs>();
                          await prefs.setGuestMode(false);
                          await prefs.setAuthAudience('visitor');
                          Get.toNamed(Routes.loginScreen);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ManagerColors.primaryColor,
                          foregroundColor: ManagerColors.white,
                          elevation: 0,
                          minimumSize: Size(0, ManagerHeight.h46),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(ManagerRadius.r10),
                          ),
                        ),
                        child: Text(
                          ManagerStrings.guestAuthSignIn,
                          style: getBoldTextStyle(
                            fontSize: ManagerFontSize.s14,
                            color: ManagerColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withOpacity(0.35),
      );
    } finally {
      _isShowing = false;
    }
  }
}
