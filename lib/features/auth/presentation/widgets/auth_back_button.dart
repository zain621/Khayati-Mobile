import 'package:app_mobile/core/resources/manager_radius.dart';
import 'package:app_mobile/core/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:app_mobile/core/resources/manager_colors.dart';
import 'package:app_mobile/core/resources/manager_height.dart';
import 'package:app_mobile/core/resources/manager_width.dart';
import 'package:get/get.dart';

/// Reusable back button for auth screens.
/// Never pops into an empty stack (that caused the black screen).
class AuthBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  /// Used when there is nothing to pop.
  final String fallbackRoute;

  const AuthBackButton({
    super.key,
    this.onTap,
    this.fallbackRoute = Routes.welcomeScreen,
  });

  /// Safe back for any auth screen — prefer stack pop, else known route.
  static void safeBack({
    BuildContext? context,
    String fallbackRoute = Routes.welcomeScreen,
  }) {
    final nav = context != null ? Navigator.of(context) : Get.key.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return;
    }
    if (Get.key.currentState?.canPop() == true) {
      Get.back();
      return;
    }
    Get.offAllNamed(fallbackRoute);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ??
          () => safeBack(context: context, fallbackRoute: fallbackRoute),
      child: Container(
        width: ManagerWidth.w38,
        height: ManagerHeight.h38,
        decoration: BoxDecoration(
          color: ManagerColors.primaryColor.withOpacity(0.04),
          borderRadius: BorderRadius.circular(ManagerRadius.r8),
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          color: ManagerColors.primaryColor,
          size: 20,
        ),
      ),
    );
  }
}
