import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/models/log_entry.dart';
import 'package:parenting_pulse/providers/entries_provider.dart';

/// Whether the active child has a reflection entry for today.
final todayReflectionProvider =
    Provider.family<LogEntry?, String>((ref, childId) {
  final all = ref.watch(entriesProvider);
  final today = DateTime.now();
  return all.where((e) {
    return e.childId == childId &&
        e.kind == LogKind.reflection &&
        e.at.year == today.year &&
        e.at.month == today.month &&
        e.at.day == today.day;
  }).firstOrNull;
});

/// Evening reflection streak: consecutive days with at least one reflection.
final reflectionStreakProvider = Provider.family<int, String>((ref, childId) {
  final all = ref
      .watch(entriesProvider)
      .where((e) => e.childId == childId && e.kind == LogKind.reflection)
      .toList();
  if (all.isEmpty) return 0;

  final days = all
      .map((e) => DateTime(e.at.year, e.at.month, e.at.day))
      .toSet()
      .toList()
    ..sort((a, b) => b.compareTo(a));

  final today = DateTime.now();
  final todayKey = DateTime(today.year, today.month, today.day);
  var cursor = days.first == todayKey
      ? todayKey
      : days.first == todayKey.subtract(const Duration(days: 1))
          ? todayKey.subtract(const Duration(days: 1))
          : null;
  if (cursor == null) return 0;

  var count = 0;
  final daySet = days.toSet();
  while (daySet.contains(cursor)) {
    count++;
    cursor = cursor!.subtract(const Duration(days: 1));
  }
  return count;
});
