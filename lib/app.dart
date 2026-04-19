import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/providers/ad_provider.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';
import 'package:parenting_pulse/providers/navigation_provider.dart';
import 'package:parenting_pulse/screens/dashboard_screen.dart';
import 'package:parenting_pulse/screens/log_screen.dart';
import 'package:parenting_pulse/screens/milestones_screen.dart';
import 'package:parenting_pulse/screens/settings_screen.dart';
import 'package:parenting_pulse/screens/tips_screen.dart';

class ParentingPulseApp extends ConsumerStatefulWidget {
  const ParentingPulseApp({super.key});

  @override
  ConsumerState<ParentingPulseApp> createState() => _ParentingPulseAppState();
}

class _ParentingPulseAppState extends ConsumerState<ParentingPulseApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final iap = ref.read(iapServiceProvider);
      iap.onPurchaseSuccess = (productId) {
        ref.read(premiumProvider.notifier).activate(productId);
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parenting Pulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _AppShell(),
    );
  }
}

class _AppShell extends ConsumerWidget {
  const _AppShell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(tabProvider);
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut)),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(tab),
          child: _screenFor(tab),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          _BannerAdSlot(),
          _BottomNav(),
        ],
      ),
    );
  }

  Widget _screenFor(AppTab t) {
    switch (t) {
      case AppTab.home:
        return const DashboardScreen();
      case AppTab.log:
        return const LogScreen();
      case AppTab.milestones:
        return const MilestonesScreen();
      case AppTab.tips:
        return const TipsScreen();
      case AppTab.settings:
        return const SettingsScreen();
    }
  }
}

/// Banner ad above the bottom nav. Hidden for premium users, hidden when no
/// ad is loaded. Re-checks every build via Riverpod watch.
class _BannerAdSlot extends ConsumerWidget {
  const _BannerAdSlot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(isPremiumProvider);
    if (isPremium) return const SizedBox.shrink();
    final ad = ref.watch(adServiceProvider).buildBanner();
    if (ad == null) return const SizedBox.shrink();
    return Center(child: ad);
  }
}

class _BottomNav extends ConsumerWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(tabProvider);
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.outline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: tab == AppTab.home,
              onTap: () => ref.read(tabProvider.notifier).go(AppTab.home),
            ),
            _NavItem(
              icon: Icons.auto_stories_rounded,
              label: 'Journal',
              selected: tab == AppTab.log,
              onTap: () => ref.read(tabProvider.notifier).go(AppTab.log),
            ),
            _NavItem(
              icon: Icons.flag_rounded,
              label: 'Firsts',
              selected: tab == AppTab.milestones,
              onTap: () =>
                  ref.read(tabProvider.notifier).go(AppTab.milestones),
            ),
            _NavItem(
              icon: Icons.tips_and_updates_rounded,
              label: 'Tips',
              selected: tab == AppTab.tips,
              onTap: () => ref.read(tabProvider.notifier).go(AppTab.tips),
            ),
            _NavItem(
              icon: Icons.settings_rounded,
              label: 'You',
              selected: tab == AppTab.settings,
              onTap: () =>
                  ref.read(tabProvider.notifier).go(AppTab.settings),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.coral : AppTheme.mute;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.coral.withValues(alpha: 0.10) : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
