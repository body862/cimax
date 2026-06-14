import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../routes/app_router.dart';

class BottomNavBar extends StatelessWidget {
  final Widget child;
  const BottomNavBar({super.key, required this.child});

  static int _getIndex(String location) {
    if (location.startsWith(AppRoutes.home)) return 0;
    if (location.startsWith(AppRoutes.browse)) return 1;
    if (location.startsWith(AppRoutes.search)) return 2;
    if (location.startsWith(AppRoutes.watchlist)) return 3;
    if (location.startsWith(AppRoutes.profile)) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _getIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded,
                    label: 'Home', isActive: currentIndex == 0,
                    onTap: () => context.go(AppRoutes.home)),
                _NavItem(icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded,
                    label: 'Browse', isActive: currentIndex == 1,
                    onTap: () => context.go(AppRoutes.browse)),
                _NavItem(icon: Icons.search_rounded, activeIcon: Icons.search_rounded,
                    label: 'Search', isActive: currentIndex == 2,
                    onTap: () => context.go(AppRoutes.search)),
                _NavItem(icon: Icons.bookmark_outline_rounded, activeIcon: Icons.bookmark_rounded,
                    label: 'Watchlist', isActive: currentIndex == 3,
                    onTap: () => context.go(AppRoutes.watchlist)),
                _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded,
                    label: 'Profile', isActive: currentIndex == 4,
                    onTap: () => context.go(AppRoutes.profile)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.activeIcon,
    required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(isActive ? activeIcon : icon,
              color: isActive ? AppColors.primaryLight : AppColors.textHint, size: 22),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 10, fontFamily: 'Poppins',
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.primaryLight : AppColors.textHint)),
          if (isActive) ...[
            const SizedBox(height: 3),
            Container(width: 4, height: 4,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryLight)),
          ],
        ]),
      ),
    );
  }
}