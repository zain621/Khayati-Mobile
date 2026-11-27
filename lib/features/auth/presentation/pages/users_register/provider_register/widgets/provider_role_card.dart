import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_font_size.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/resources/manager_styles.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:app_mobile/core/widgets/custom_svg_image.dart';
import 'package:flutter/material.dart';

/// Reusable role selection card for provider registration step 1.
/// Icon-only badge (no photos).
class ProviderRoleCard extends StatelessWidget {
  final String svgIconPath;
  final String title;
  final String subtitle;
  final List<String> tags;
  final bool isSelected;
  final VoidCallback onTap;

  /// When set, shows Sign Up / Sign In actions on the card.
  final VoidCallback? onSignUp;
  final VoidCallback? onSignIn;

  const ProviderRoleCard({
    super.key,
    required this.svgIconPath,
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.isSelected,
    required this.onTap,
    this.onSignUp,
    this.onSignIn,
  });

  bool get _showAuthActions => onSignUp != null && onSignIn != null;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.all(ManagerWidth.w12),
        decoration: BoxDecoration(
          color: ManagerColors.white,
          borderRadius: BorderRadius.circular(ManagerRadius.r12),
          border: Border.all(
            color: isSelected
                ? ManagerColors.primaryColor.withOpacity(0.55)
                : ManagerColors.greyWhiteColor.withOpacity(0.18),
            width: isSelected ? 1.4 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: ManagerColors.primaryColor.withOpacity(0.1),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: ManagerColors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Icon badge — larger, keep SVG own colors (teal + gold).
                Container(
                  width: ManagerWidth.w64,
                  height: ManagerHeight.h64,
                  decoration: BoxDecoration(
                    color: ManagerColors.primaryColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(ManagerRadius.r12),
                  ),
                  alignment: Alignment.center,
                  child: CustomSvgImage(
                    path: svgIconPath,
                    width: ManagerWidth.w40,
                    height: ManagerHeight.h40,
                  ),
                ),
                SizedBox(width: ManagerWidth.w14),

                /// Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: getBoldTextStyle(
                          fontSize: ManagerFontSize.s13,
                          color: ManagerColors.black,
                        ),
                      ),
                      SizedBox(height: ManagerHeight.h4),
                      Text(
                        subtitle,
                        style: getRegularTextStyle(
                          fontSize: ManagerFontSize.s11,
                          color: ManagerColors.greyWhiteColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: ManagerHeight.h8),
                      Wrap(
                        spacing: ManagerWidth.w6,
                        runSpacing: ManagerHeight.h4,
                        children: tags.map((tag) => _buildTag(tag)).toList(),
                      ),
                    ],
                  ),
                ),

                if (!_showAuthActions) ...[
                  SizedBox(width: ManagerWidth.w8),

                  /// Radio indicator (register step only)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? ManagerColors.primaryColor
                            : ManagerColors.greyWhiteColor.withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: ManagerColors.primaryColor,
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ],
            ),

            if (_showAuthActions) ...[
              SizedBox(height: ManagerHeight.h14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: ManagerHeight.h44,
                      child: OutlinedButton(
                        onPressed: onSignUp,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ManagerColors.primaryColor,
                          backgroundColor: ManagerColors.white,
                          side: const BorderSide(
                            color: ManagerColors.primaryColor,
                            width: 1.5,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(ManagerRadius.r22),
                          ),
                        ),
                        child: Text(
                          ManagerStrings.guestAuthSignUp,
                          style: getBoldTextStyle(
                            fontSize: ManagerFontSize.s13,
                            color: ManagerColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: ManagerWidth.w10),
                  Expanded(
                    child: SizedBox(
                      height: ManagerHeight.h44,
                      child: ElevatedButton(
                        onPressed: onSignIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ManagerColors.primaryColor,
                          foregroundColor: ManagerColors.white,
                          elevation: 0,
                          shadowColor: ManagerColors.primaryColor.withOpacity(0.25),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(ManagerRadius.r22),
                          ),
                        ),
                        child: Text(
                          ManagerStrings.guestAuthSignIn,
                          style: getBoldTextStyle(
                            fontSize: ManagerFontSize.s13,
                            color: ManagerColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ManagerWidth.w8,
        vertical: ManagerHeight.h4,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? ManagerColors.primaryColor.withOpacity(0.08)
            : ManagerColors.backgroundTabBar,
        borderRadius: BorderRadius.circular(ManagerRadius.r5),
      ),
      child: Text(
        tag,
        style: getRegularTextStyle(
          fontSize: ManagerFontSize.s10,
          color: isSelected
              ? ManagerColors.primaryColor
              : ManagerColors.greyWhiteColor,
        ),
      ),
    );
  }
}
