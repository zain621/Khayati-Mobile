import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/core/util/guest_access.dart';
import 'package:flutter/material.dart';

/// Soft premium invite strip for guest browse mode.
class GuestHomeBanner extends StatelessWidget {
  const GuestHomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ManagerWidth.w16),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          ManagerWidth.w14,
          ManagerHeight.h12,
          ManagerWidth.w14,
          ManagerHeight.h12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ManagerColors.primaryColor,
              ManagerColors.primaryColor.withOpacity(0.82),
              const Color(0xFF1F4A3C),
            ],
          ),
          borderRadius: BorderRadius.circular(ManagerRadius.r16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ManagerStrings.guestHomeBannerTitle,
              style: getBoldTextStyle(
                fontSize: ManagerFontSize.s15,
                color: ManagerColors.white,
              ),
            ),
            SizedBox(height: ManagerHeight.h6),
            Text(
              ManagerStrings.guestHomeBannerSubtitle,
              style: getRegularTextStyle(
                fontSize: ManagerFontSize.s12,
                color: ManagerColors.white.withOpacity(0.88),
              ),
            ),
            SizedBox(height: ManagerHeight.h10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    onPressed: GuestAccess.goToSignUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ManagerColors.white,
                      foregroundColor: ManagerColors.primaryColor,
                      elevation: 0,
                      minimumSize: Size(0, ManagerHeight.h40),
                      padding: EdgeInsets.symmetric(
                        horizontal: ManagerWidth.w8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(ManagerRadius.r10),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        ManagerStrings.guestHomeBannerCta,
                        maxLines: 1,
                        softWrap: false,
                        style: getBoldTextStyle(
                          fontSize: ManagerFontSize.s12,
                          color: ManagerColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: ManagerWidth.w10),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: GuestAccess.goToSignIn,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ManagerColors.white,
                      side: BorderSide(
                        color: ManagerColors.white.withOpacity(0.7),
                      ),
                      minimumSize: Size(0, ManagerHeight.h40),
                      padding: EdgeInsets.symmetric(
                        horizontal: ManagerWidth.w8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(ManagerRadius.r10),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        ManagerStrings.guestAuthSignIn,
                        maxLines: 1,
                        softWrap: false,
                        style: getBoldTextStyle(
                          fontSize: ManagerFontSize.s12,
                          color: ManagerColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
