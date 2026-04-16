import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/milestone.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/milestones_provider.dart';
import 'package:parenting_pulse/widgets/common/soft_card.dart';

class MilestonesScreen extends ConsumerWidget {
  const MilestonesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(childrenProvider).active;
    if (active == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Add a child to see their milestone journey.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final items = ref.watch(milestonesForChildProvider(active.id));
    final achieved = items.where((m) => m.achieved).length;
    final total = items.length;

    final grouped = _groupByAge(items);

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
            Text('MILESTONES',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.mute,
                )),
            const SizedBox(height: 4),
            Text('${active.name}’s firsts',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 18),
            _ProgressHero(achieved: achieved, total: total, childMonths: active.ageInMonths),
            const SizedBox(height: 18),
            for (final entry in grouped.entries) ...[
              _AgeHeader(months: entry.key, childMonths: active.ageInMonths),
              ...entry.value.map((m) => _MilestoneTile(m: m)),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                icon: const Icon(Icons.add, color: AppTheme.coral),
                label: const Text('Add custom milestone',
                    style: TextStyle(
                        color: AppTheme.coral, fontWeight: FontWeight.w700)),
                onPressed: () => _addCustom(context, ref, active.id),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<int, List<Milestone>> _groupByAge(List<Milestone> m) {
    final map = <int, List<Milestone>>{};
    for (final x in m) {
      final age = x.typicalAgeMonths ?? -1;
      map.putIfAbsent(age, () => []).add(x);
    }
    final keys = map.keys.toList()..sort();
    return {for (final k in keys) k: map[k]!};
  }

  Future<void> _addCustom(
      BuildContext context, WidgetRef ref, String childId) async {
    final ctrl = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppTheme.bg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New milestone',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  labelText: 'Title',
                  filled: true,
                  fillColor: AppTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.outline),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.coral,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    final t = ctrl.text.trim();
                    if (t.isEmpty) return;
                    await ref.read(milestonesProvider.notifier).add(
                          Milestone(
                            id: 'm${DateTime.now().microsecondsSinceEpoch}',
                            childId: childId,
                            title: t,
                            category: 'Custom',
                          ),
                        );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  child: const Text('Add',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressHero extends StatelessWidget {
  final int achieved;
  final int total;
  final int childMonths;
  const _ProgressHero(
      {required this.achieved,
      required this.total,
      required this.childMonths});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : achieved / total;
    return SoftCard(
      padding: const EdgeInsets.all(18),
      color: const Color(0xFFF0F8F2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('$achieved',
                  style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.sage,
                      height: 1)),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('of $total achieved',
                    style: const TextStyle(
                        color: AppTheme.mute,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 10,
              backgroundColor: AppTheme.sage.withValues(alpha: 0.18),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTheme.sage),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Every child is on their own timeline. Use this as a map, not a race.',
            style: TextStyle(color: AppTheme.mute, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _AgeHeader extends StatelessWidget {
  final int months;
  final int childMonths;
  const _AgeHeader({required this.months, required this.childMonths});

  @override
  Widget build(BuildContext context) {
    String label;
    if (months < 0) {
      label = 'Custom';
    } else if (months < 24) {
      label = '$months months';
    } else {
      label = '${months ~/ 12} years';
    }
    final isPast = months >= 0 && months <= childMonths;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: isPast ? AppTheme.sage : AppTheme.outline,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(label.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.3,
                fontWeight: FontWeight.w800,
                color: isPast ? AppTheme.sage : AppTheme.mute,
              )),
        ],
      ),
    );
  }
}

class _MilestoneTile extends ConsumerWidget {
  final Milestone m;
  const _MilestoneTile({required this.m});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: SoftCard(
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(milestonesProvider.notifier).toggle(m.id);
        },
        padding: const EdgeInsets.all(14),
        color: m.achieved ? const Color(0xFFEAF5EE) : AppTheme.card,
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: m.achieved ? AppTheme.sage : AppTheme.surface,
                border: Border.all(
                  color: m.achieved ? AppTheme.sage : AppTheme.outline,
                  width: 2,
                ),
              ),
              child: m.achieved
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.ink,
                      decoration: m.achieved ? null : null,
                    ),
                  ),
                  if (m.category != null || m.achievedAt != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      m.achievedAt != null
                          ? 'Done ${DateFormat.yMMMd().format(m.achievedAt!)}'
                          : (m.category ?? ''),
                      style: const TextStyle(
                        color: AppTheme.mute,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
