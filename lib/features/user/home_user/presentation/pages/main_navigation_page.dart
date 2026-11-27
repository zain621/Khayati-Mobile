import 'package:app_mobile/core/resources/manager_strings.dart';
import 'package:app_mobile/core/util/guest_access.dart';
import 'package:app_mobile/features/user/create_order/presentation/pages/create_order_screen.dart';
import 'package:app_mobile/features/user/home_user/presentation/controller/main_navigation_controller.dart';
import 'package:app_mobile/features/user/home_user/presentation/pages/home_user_screen.dart';
import 'package:app_mobile/features/user/all_products/presentation/pages/all_products_screen.dart';
import 'package:app_mobile/features/user/all_products/domain/di/di.dart'
    as all_products_di;
import 'package:app_mobile/features/user/chat/presentation/pages/user_conversations_screen.dart';
import 'package:app_mobile/features/user/home_user/presentation/widgets/guest_locked_tab.dart';
import 'package:app_mobile/features/user/home_user/presentation/widgets/home_bottom_nav.dart';
import 'package:app_mobile/features/user/my_oredrs/presentation/pages/my_orders_user_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Main Navigation Page - صفحة التنقل الرئيسية
/// Contains the bottom navigation with FAB and switches between pages
class MainNavigationPage extends GetView<MainNavigationController> {
  const MainNavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure products DI is ready for the Products tab.
    all_products_di.initAllProducts();
    final isGuest = GuestAccess.isGuest || !GuestAccess.isLoggedIn;

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        body: Obx(
          () => IndexedStack(
            index: controller.currentIndex.value,
            children: [
              const HomeUserScreen(),
              // Guests never mount auth-only tabs (avoids 401 snackbars).
              if (isGuest)
                GuestLockedTab(
                  title: ManagerStrings.guestLockedOrdersTitle,
                  message: ManagerStrings.guestLockedOrdersMessage,
                  icon: Icons.receipt_long_rounded,
                )
              else
                const MyOrdersUserScreen(),
              const AllProductsScreen(showBackButton: false),
              if (isGuest)
                GuestLockedTab(
                  title: ManagerStrings.guestLockedMessagesTitle,
                  message: ManagerStrings.guestLockedMessagesMessage,
                  icon: Icons.chat_bubble_outline_rounded,
                )
              else
                const UserConversationsScreen(),
            ],
          ),
        ),
        bottomNavigationBar: Obx(
          () => HomeBottomNav(
            currentIndex: controller.currentIndex.value,
            onItemTapped: controller.onItemTapped,
            onFabTapped: () => _onFabPressed(context),
          ),
        ),
      ),
    );
  }

  Future<void> _onFabPressed(BuildContext context) async {
    final allowed = await GuestAccess.ensureAuthenticated(
      message: ManagerStrings.guestAuthRequiredMessage,
    );
    if (!allowed || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CreateOrderScreen(),
      ),
    );
  }
}
