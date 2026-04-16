import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/child_profile.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/entries_provider.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';
import 'package:parenting_pulse/screens/child_manage_sheet.dart';
import 'package:parenting_pulse/screens/paywall_screen.dart';
import 'package:parenting_pulse/widgets/common/child_avatar.dart';
import 'package:parenting_pulse/widgets/common/soft_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider).all;
    final entriesTotal = ref.watch(entriesProvider).length;
    final isPremium = ref.watch(isPremiumProvider);

    return SafeArea(
      child: ResponsiveContentBox(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.s(20),
            context.s(18),
            context.s(20),
            context.s(120),
          ),
          children: [
            Text('SETTINGS',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.mute,
                )),
            const SizedBox(height: 4),
            Text('Your family',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 18),
            _PremiumBanner(isPremium: isPremium),
            const SizedBox(height: 18),
            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final c in children) _childTile(context, ref, c),
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline,
                        color: AppTheme.coral),
                    title: const Text('Add another child',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: isPremium
                        ? null
                        : const Text(
                            'Free plan includes 1 child. Tap to upgrade.',
                            style: TextStyle(color: AppTheme.mute),
                          ),
                    onTap: () {
                      if (!isPremium && children.isNotEmpty) {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const PaywallScreen(),
                        ));
                        return;
                      }
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const ChildManageSheet(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('About',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('Children', '${children.length}'),
                  const Divider(height: 24, color: AppTheme.outline),
                  _infoRow('Logs', '$entriesTotal'),
                  const Divider(height: 24, color: AppTheme.outline),
                  _infoRow('Version', '1.0.0'),
                  const SizedBox(height: 6),
                  const Text(
                    'Everything you log stays on this device. No account needed, '
                    'no cloud sync, no tracking. Your family story belongs to you.',
                    style: TextStyle(
                      color: AppTheme.mute,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _childTile(BuildContext context, WidgetRef ref, ChildProfile c) {
    return ListTile(
      leading: ChildAvatar(child: c, size: 44),
      title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(c.ageLabel,
          style: const TextStyle(color: AppTheme.mute)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.mute),
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => ChildManageSheet(editing: c),
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.mute, fontWeight: FontWeight.w600)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  final bool isPremium;
  const _PremiumBanner({required this.isPremium});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const PaywallScreen(),
          ));
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: isPremium
                ? AppTheme.sageGradient
                : AppTheme.coralGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: (isPremium ? AppTheme.sage : AppTheme.coral)
                    .withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isPremium ? Icons.favorite : Icons.auto_awesome,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPremium ? 'Pulse+ active' : 'Upgrade to Pulse+',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPremium
                          ? 'Thanks for keeping parenting apps honest.'
                          : 'Unlimited children · milestone photos · PDFs for your doctor.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: Colors.white, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
