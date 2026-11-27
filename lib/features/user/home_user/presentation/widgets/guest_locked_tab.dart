import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/core/util/guest_access.dart';
import 'package:flutter/material.dart';

/// Soft placeholder for Orders / Messages while browsing as guest.
class GuestLockedTab extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const GuestLockedTab({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.lock_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F1),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: ManagerWidth.w32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: ManagerWidth.w88,
                  height: ManagerWidth.w88,
                  decoration: BoxDecoration(
                    color: ManagerColors.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: ManagerFontSize.s36,
                    color: ManagerColors.primaryColor,
                  ),
                ),
                SizedBox(height: ManagerHeight.h20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: getBoldTextStyle(
                    fontSize: ManagerFontSize.s18,
                    color: ManagerColors.primaryColor,
                  ),
                ),
                SizedBox(height: ManagerHeight.h10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: getRegularTextStyle(
                    fontSize: ManagerFontSize.s13,
                    color: ManagerColors.greyWhiteColor,
                  ),
                ),
                SizedBox(height: ManagerHeight.h24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => GuestAccess.ensureAuthenticated(
                      message: ManagerStrings.guestAuthRequiredMessage,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ManagerColors.primaryColor,
                      foregroundColor: ManagerColors.white,
                      elevation: 0,
                      minimumSize: Size(0, ManagerHeight.h48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(ManagerRadius.r12),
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
                SizedBox(height: ManagerHeight.h10),
                TextButton(
                  onPressed: () => GuestAccess.ensureAuthenticated(
                    message: ManagerStrings.guestAuthRequiredMessage,
                  ),
                  child: Text(
                    ManagerStrings.guestAuthSignUp,
                    style: getBoldTextStyle(
                      fontSize: ManagerFontSize.s13,
                      color: ManagerColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
