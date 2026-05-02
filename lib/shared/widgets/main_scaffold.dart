import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/notifications_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_router.dart';

class MainScaffold extends ConsumerWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  static const _navItems = [
    _NavItem(icon: Icons.home_rounded, route: AppRoutes.dashboard),
    _NavItem(icon: Icons.notifications_active_rounded, route: AppRoutes.requests),
    _NavItem(icon: Icons.history_rounded, route: AppRoutes.history),
    _NavItem(icon: Icons.account_balance_wallet_rounded, route: AppRoutes.earnings),
    _NavItem(icon: Icons.person_rounded, route: AppRoutes.profile),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    int currentIndex = _navItems.indexWhere(
      (item) => location.startsWith(item.route),
    );
    if (currentIndex == -1) currentIndex = 0;

    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final double extraBottom = bottomPadding > 0 ? bottomPadding + 8.h : 20.h;

    return Scaffold(
      body: child,
      bottomNavigationBar: SizedBox(
        height: 68.h + extraBottom,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, extraBottom / 2),
            child: Container(
              height: 68.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(100),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 40,
                    offset: Offset(0, 10),
                    spreadRadius: -5,
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(_navItems.length, (i) {
                  final unread = i == _navItems.length - 1
                      ? ref.watch(unreadNotificationsCountProvider)
                      : 0;
                  return _NavTab(
                    icon: _navItems[i].icon,
                    isActive: i == currentIndex,
                    badgeCount: unread,
                    onTap: () => context.go(_navItems[i].route),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavTab({
    required this.icon,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 48.w,
        height: 48.w,
        decoration: isActive
            ? const BoxDecoration(
                color: Color(0xFF1A1A1A),
                shape: BoxShape.circle,
              )
            : const BoxDecoration(shape: BoxShape.circle),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Icon(
                icon,
                size: 22.r,
                color: isActive ? Colors.white : AppColors.textTertiary,
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                top: 6.r,
                right: 6.r,
                child: Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String route;
  const _NavItem({required this.icon, required this.route});
}
