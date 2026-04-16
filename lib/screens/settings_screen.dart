import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/child_profile.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/entries_provider.dart';
import 'package:parenting_pulse/screens/child_manage_sheet.dart';
import 'package:parenting_pulse/widgets/common/child_avatar.dart';
import 'package:parenting_pulse/widgets/common/soft_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider).all;
    final entriesTotal = ref.watch(entriesProvider).length;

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
                    onTap: () {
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
