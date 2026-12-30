import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/oppora_scope.dart';
import 'explore_screen.dart';
import 'flashcards_screen.dart';
import 'home_screen.dart';
import 'quiz_screen.dart';
import 'saved_screen.dart';

class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({super.key});

  static const _pages = <Widget>[
    HomeScreen(),
    ExploreScreen(),
    FlashcardsScreen(),
    QuizScreen(),
    SavedScreen(),
  ];

  static const _destinations = <_NavItem>[
    _NavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _NavItem(
      label: 'Search',
      icon: Icons.search_outlined,
      selectedIcon: Icons.search_rounded,
    ),
    _NavItem(
      label: 'Cards',
      icon: Icons.style_outlined,
      selectedIcon: Icons.style_rounded,
    ),
    _NavItem(
      label: 'Quiz',
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz_rounded,
    ),
    _NavItem(
      label: 'Saved',
      icon: Icons.bookmarks_outlined,
      selectedIcon: Icons.bookmarks_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = OpporaScope.of(context);
    final selectedIndex = controller.selectedTabIndex;
    final screenSize = Responsive.sizeOf(context);
    final useRail = screenSize != ScreenSize.compact;

    if (useRail) {
      final isExtended = screenSize == ScreenSize.expanded;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              extended: isExtended,
              onDestinationSelected: controller.setTabIndex,
              labelType: isExtended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: isExtended ? AppSpacing.md : AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            AppTheme.oppositeAccent,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    if (isExtended) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        AppConstants.appName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              destinations: [
                for (final item in _destinations)
                  NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: controller.isInitialized
                  ? AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.015),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey<int>(selectedIndex),
                        child: _pages[selectedIndex],
                      ),
                    )
                  : const DashboardSkeleton(),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: controller.isInitialized
          ? AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.015),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(selectedIndex),
                child: _pages[selectedIndex],
              ),
            )
          : const DashboardSkeleton(),
      bottomNavigationBar: NavigationBar(
        animationDuration: const Duration(milliseconds: 300),
        selectedIndex: selectedIndex,
        onDestinationSelected: controller.setTabIndex,
        destinations: [
          for (final item in _destinations)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.label,
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
