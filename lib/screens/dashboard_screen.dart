import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/data/tips_data.dart';
import 'package:parenting_pulse/core/models/log_entry.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/entries_provider.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';
import 'package:parenting_pulse/providers/navigation_provider.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';
import 'package:parenting_pulse/providers/reflection_provider.dart';
import 'package:parenting_pulse/screens/child_manage_sheet.dart';
import 'package:parenting_pulse/screens/paywall_screen.dart';
import 'package:parenting_pulse/screens/quick_log_sheet.dart';
import 'package:parenting_pulse/screens/reflection_screen.dart';
import 'package:parenting_pulse/widgets/common/child_avatar.dart';
import 'package:parenting_pulse/widgets/common/soft_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider);
    final active = children.active;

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
            _Header(activeChildLabel: active?.name ?? 'Welcome'),
            SizedBox(height: context.s(16)),
            _ChildStrip(
              onAddPressed: () => _openAddChild(context, ref),
            ),
            SizedBox(height: context.s(20)),
            if (active == null)
              _EmptyHero(onPrimary: () => _openAddChild(context, ref))
            else ...[
              _TodaySnapshot(childId: active.id),
              SizedBox(height: context.s(16)),
              _DailyTipCard(),
              SizedBox(height: context.s(16)),
              _NightlyReflectionCard(childId: active.id),
              SizedBox(height: context.s(16)),
              _QuickActions(childId: active.id),
              SizedBox(height: context.s(16)),
              _StreakAndMoodRow(childId: active.id),
              SizedBox(height: context.s(16)),
              _RecentEntries(childId: active.id),
            ],
          ],
        ),
      ),
    );
  }

  void _openAddChild(BuildContext context, WidgetRef ref) {
    final isPremium = ref.read(isPremiumProvider);
    final existing = ref.read(childrenProvider).all.length;
    // Blueprint-aligned free cap: 1 child. Premium unlocks unlimited.
    if (!isPremium && existing >= 1) {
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
  }
}

class _Header extends StatelessWidget {
  final String activeChildLabel;
  const _Header({required this.activeChildLabel});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greet = _greeting(now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat('EEEE • MMM d').format(now).toUpperCase(),
          style: TextStyle(
            fontSize: context.s(11),
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.mute,
          ),
        ),
        SizedBox(height: context.s(4)),
        Text(
          '$greet,',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          activeChildLabel,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppTheme.coral,
              ),
        ),
      ],
    );
  }

  String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }
}

class _ChildStrip extends ConsumerWidget {
  final VoidCallback onAddPressed;
  const _ChildStrip({required this.onAddPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(childrenProvider);
    return SizedBox(
      height: 88,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final c in state.all)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => ref.read(childrenProvider.notifier).setActive(c.id),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: state.activeId == c.id ||
                                  (state.activeId == null &&
                                      state.all.first.id == c.id)
                              ? 3
                              : 0,
                          color: AppTheme.coral,
                        ),
                      ),
                      child: ChildAvatar(child: c, size: 58),
                    ),
                    const SizedBox(height: 6),
                    Text(c.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        )),
                  ],
                ),
              ),
            ),
          GestureDetector(
            onTap: onAddPressed,
            child: Column(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.outline,
                      width: 2,
                    ),
                  ),
                  child: const Icon(Icons.add,
                      color: AppTheme.mute, size: 28),
                ),
                const SizedBox(height: 6),
                const Text('Add',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: AppTheme.mute,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHero extends StatelessWidget {
  final VoidCallback onPrimary;
  const _EmptyHero({required this.onPrimary});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              gradient: AppTheme.coralGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            'Your parenting pulse',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text(
            'Add your first child to start logging moods, '
            'tracking milestones, and getting science-backed daily tips.',
            style: TextStyle(color: AppTheme.mute, height: 1.4),
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.coral,
              padding:
                  const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onPrimary,
            child: const Text(
              'Add your first child',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodaySnapshot extends ConsumerWidget {
  final String childId;
  const _TodaySnapshot({required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(todayEntriesProvider(childId));
    final moods = entries.where((e) => e.kind == LogKind.mood && e.rating != null).toList();
    final avgMood = moods.isEmpty
        ? 0.0
        : moods.map((e) => e.rating!).reduce((a, b) => a + b) / moods.length;
    final sleep = entries
        .where((e) => e.kind == LogKind.sleep && e.minutes != null)
        .fold<int>(0, (s, e) => s + (e.minutes ?? 0));
    final screen = entries
        .where((e) => e.kind == LogKind.screen && e.minutes != null)
        .fold<int>(0, (s, e) => s + (e.minutes ?? 0));
    final wins = entries.where((e) => e.kind == LogKind.winWithParent).length;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TODAY',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.mute,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entries.isEmpty ? 'Nothing logged yet' : '${entries.length} log${entries.length == 1 ? '' : 's'} today',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniStat(
                icon: Icons.mood,
                label: 'Mood',
                value: moods.isEmpty
                    ? '—'
                    : AppTheme.moodEmojis[(avgMood.round() - 1).clamp(0, 4)],
                color: AppTheme.coral,
              ),
              _MiniStat(
                icon: Icons.bedtime_outlined,
                label: 'Sleep',
                value: sleep == 0 ? '—' : _minToHrs(sleep),
                color: AppTheme.sky,
              ),
              _MiniStat(
                icon: Icons.phonelink_lock_outlined,
                label: 'Screen',
                value: screen == 0 ? '—' : _minToHrs(screen),
                color: AppTheme.lilac,
              ),
              _MiniStat(
                icon: Icons.favorite_outline,
                label: 'Wins',
                value: '$wins',
                color: AppTheme.sage,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _minToHrs(int m) {
    if (m < 60) return '${m}m';
    final h = m ~/ 60;
    final rem = m % 60;
    return rem == 0 ? '${h}h' : '${h}h$rem';
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.mute),
          ),
        ],
      ),
    );
  }
}

class _DailyTipCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.read(storageServiceProvider);
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    var idx = storage.tipIndex;
    if (storage.tipSeedDate != todayKey) {
      idx = (idx + 1) % kTipsData.length;
      // Fire and forget.
      storage.setTip(todayKey, idx);
    }
    final tip = kTipsData[idx];
    return SoftCard(
      color: const Color(0xFFFFF3EC),
      onTap: () => ref.read(tabProvider.notifier).go(AppTab.tips),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.coral.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tip['category']!.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.coral,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'DAILY TIP',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.mute.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tip['title']!,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            tip['body']!,
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _NightlyReflectionCard extends ConsumerWidget {
  final String childId;
  const _NightlyReflectionCard({required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayReflectionProvider(childId));
    final streak = ref.watch(reflectionStreakProvider(childId));
    final done = today != null;

    return SoftCard(
      color: done
          ? AppTheme.lilac.withValues(alpha: 0.08)
          : const Color(0xFFF4F0FA),
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => const ReflectionScreen(),
        ));
      },
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.lilac.withValues(alpha: done ? 0.20 : 0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              today != null
                  ? AppTheme.moodEmojis[
                      ((today.rating ?? 3) - 1).clamp(0, 4)]
                  : '🌙',
              style: const TextStyle(fontSize: 22),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done ? 'Reflection saved' : 'Evening reflection',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  done
                      ? streak > 0
                          ? '$streak-day streak — keep it up!'
                          : 'Saved for today.'
                      : 'How did today feel? 30 seconds.',
                  style: const TextStyle(
                    color: AppTheme.mute,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            done ? Icons.check_circle : Icons.chevron_right,
            color: done ? AppTheme.lilac : AppTheme.mute,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  final String childId;
  const _QuickActions({required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = <_QuickAction>[
      _QuickAction(
          icon: Icons.sentiment_satisfied_alt_outlined,
          label: 'Mood',
          gradient: AppTheme.coralGradient,
          kind: LogKind.mood),
      _QuickAction(
          icon: Icons.bedtime_outlined,
          label: 'Sleep',
          gradient: AppTheme.skyGradient,
          kind: LogKind.sleep),
      _QuickAction(
          icon: Icons.restaurant_menu_outlined,
          label: 'Meal',
          gradient: AppTheme.sunGradient,
          kind: LogKind.meal),
      _QuickAction(
          icon: Icons.phonelink_lock_outlined,
          label: 'Screen',
          gradient: AppTheme.lilacGradient,
          kind: LogKind.screen),
      _QuickAction(
          icon: Icons.favorite_outline,
          label: 'Win',
          gradient: AppTheme.sageGradient,
          kind: LogKind.winWithParent),
    ];
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final a = actions[i];
          return GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => QuickLogSheet(childId: childId, initialKind: a.kind),
              );
            },
            child: Container(
              width: 96,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: a.gradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: a.gradient.colors.first.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(a.icon, color: Colors.white, size: 24),
                  Text(
                    a.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final LinearGradient gradient;
  final LogKind kind;
  _QuickAction({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.kind,
  });
}

class _StreakAndMoodRow extends ConsumerWidget {
  final String childId;
  const _StreakAndMoodRow({required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider(childId));
    final all = ref
        .watch(entriesProvider)
        .where((e) => e.childId == childId && e.kind == LogKind.mood && e.rating != null)
        .toList();
    final last7 = all
        .where((e) => DateTime.now().difference(e.at).inDays <= 6)
        .toList();
    final avg = last7.isEmpty
        ? 0.0
        : last7.map((e) => e.rating!).reduce((a, b) => a + b) / last7.length;

    return Row(
      children: [
        Expanded(
          child: SoftCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('STREAK',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.mute.withValues(alpha: 0.8),
                    )),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$streak',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.sage,
                        )),
                    const SizedBox(width: 6),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text('days',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.mute)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Consistency builds trust.',
                  style: TextStyle(color: AppTheme.mute, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SoftCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('7-DAY MOOD',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.mute.withValues(alpha: 0.8),
                    )),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      avg == 0
                          ? '—'
                          : AppTheme
                              .moodEmojis[(avg.round() - 1).clamp(0, 4)],
                      style: const TextStyle(fontSize: 30),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                          avg == 0
                              ? 'log to see'
                              : 'avg ${avg.toStringAsFixed(1)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.mute)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Last 7 days.',
                  style: TextStyle(color: AppTheme.mute, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentEntries extends ConsumerWidget {
  final String childId;
  const _RecentEntries({required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref
        .watch(entriesProvider)
        .where((e) => e.childId == childId)
        .take(4)
        .toList();
    if (all.isEmpty) {
      return SoftCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.auto_stories_outlined,
                color: AppTheme.mute, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Your recent logs will show up here once you start tracking.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Text(
            'Recent',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
              fontSize: context.s(15),
            ),
          ),
        ),
        ...all.map((e) => _EntryTile(entry: e)),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  final LogEntry entry;
  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final data = _kindMeta(entry.kind);
    final subtitleBits = <String>[];
    if (entry.rating != null) {
      subtitleBits.add(AppTheme.moodLabels[(entry.rating! - 1).clamp(0, 4)]);
    }
    if (entry.minutes != null) subtitleBits.add('${entry.minutes} min');
    if (entry.label != null && entry.label!.isNotEmpty) {
      subtitleBits.add(entry.label!);
    }
    if (entry.note != null && entry.note!.isNotEmpty) {
      subtitleBits.add(entry.note!);
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(data.icon, color: data.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    )),
                if (subtitleBits.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitleBits.join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.mute,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            DateFormat('h:mm a').format(entry.at),
            style: const TextStyle(color: AppTheme.mute, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _KindMeta {
  final IconData icon;
  final Color color;
  final String label;
  const _KindMeta(this.icon, this.color, this.label);
}

_KindMeta _kindMeta(LogKind k) {
  switch (k) {
    case LogKind.mood:
      return const _KindMeta(Icons.mood, AppTheme.coral, 'Mood');
    case LogKind.sleep:
      return const _KindMeta(Icons.bedtime_outlined, AppTheme.sky, 'Sleep');
    case LogKind.meal:
      return const _KindMeta(Icons.restaurant_menu_outlined, AppTheme.sun, 'Meal');
    case LogKind.screen:
      return const _KindMeta(Icons.phonelink_lock_outlined, AppTheme.lilac, 'Screen');
    case LogKind.activity:
      return const _KindMeta(Icons.directions_run, AppTheme.sage, 'Activity');
    case LogKind.note:
      return const _KindMeta(Icons.edit_note, AppTheme.mute, 'Note');
    case LogKind.winWithParent:
      return const _KindMeta(Icons.favorite_outline, AppTheme.sage, 'Connection win');
    case LogKind.reflection:
      return const _KindMeta(Icons.nightlight_round, AppTheme.lilac, 'Evening reflection');
  }
}
