import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/log_entry.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/entries_provider.dart';
import 'package:parenting_pulse/screens/quick_log_sheet.dart';
import 'package:parenting_pulse/widgets/common/soft_card.dart';

class LogScreen extends ConsumerWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(childrenProvider).active;
    if (active == null) {
      return const _NoChildState();
    }
    final all = ref.watch(entriesProvider).where((e) => e.childId == active.id).toList();
    final grouped = _groupByDay(all);

    return SafeArea(
      child: ResponsiveContentBox(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.s(20),
                  context.s(18),
                  context.s(20),
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'JOURNAL',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.mute,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${active.name}’s story',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Log'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.coral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => QuickLogSheet(
                            childId: active.id,
                            initialKind: LogKind.mood,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (all.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyLog(),
              )
            else ...[
              for (final entry in grouped.entries)
                SliverToBoxAdapter(
                  child: _DaySection(day: entry.key, entries: entry.value),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ],
        ),
      ),
    );
  }

  Map<DateTime, List<LogEntry>> _groupByDay(List<LogEntry> entries) {
    final map = <DateTime, List<LogEntry>>{};
    for (final e in entries) {
      final key = DateTime(e.at.year, e.at.month, e.at.day);
      map.putIfAbsent(key, () => []).add(e);
    }
    final sorted = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final k in sorted) k: map[k]!};
  }
}

class _DaySection extends StatelessWidget {
  final DateTime day;
  final List<LogEntry> entries;
  const _DaySection({required this.day, required this.entries});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    String label;
    if (day.year == today.year && day.month == today.month && day.day == today.day) {
      label = 'Today';
    } else if (day.year == yesterday.year && day.month == yesterday.month && day.day == yesterday.day) {
      label = 'Yesterday';
    } else {
      label = DateFormat('EEEE, MMM d').format(day);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.mute,
            ),
          ),
          const SizedBox(height: 8),
          for (final e in entries) _LogRow(entry: e),
        ],
      ),
    );
  }
}

class _LogRow extends ConsumerWidget {
  final LogEntry entry;
  const _LogRow({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = _kindMeta(entry.kind);
    final bits = <String>[];
    if (entry.rating != null) {
      bits.add(AppTheme.moodLabels[(entry.rating! - 1).clamp(0, 4)]);
    }
    if (entry.minutes != null) bits.add('${entry.minutes} min');
    if (entry.label?.isNotEmpty ?? false) bits.add(entry.label!);

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        ref.read(entriesProvider.notifier).remove(entry.id);
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.coral,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: SoftCard(
          padding: const EdgeInsets.all(14),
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
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (bits.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(bits.join(' · '),
                          style: const TextStyle(
                              color: AppTheme.mute, fontSize: 12)),
                    ],
                    if (entry.note?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 4),
                      Text(entry.note!,
                          style: const TextStyle(fontSize: 13)),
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
        ),
      ),
    );
  }
}

class _EmptyLog extends StatelessWidget {
  const _EmptyLog();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.coral.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_stories_outlined,
                  color: AppTheme.coral, size: 38),
            ),
            const SizedBox(height: 16),
            Text(
              'Your journal is quiet.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap "Log" to capture a mood, meal, nap, or\nconnection win.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.mute, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoChildState extends StatelessWidget {
  const _NoChildState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Add a child from the Home tab to start journaling.',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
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
      return const _KindMeta(Icons.phonelink_lock_outlined, AppTheme.lilac, 'Screen time');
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
