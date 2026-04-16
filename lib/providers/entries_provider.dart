import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/models/log_entry.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';

final entriesProvider =
    NotifierProvider<EntriesNotifier, List<LogEntry>>(EntriesNotifier.new);

class EntriesNotifier extends Notifier<List<LogEntry>> {
  @override
  List<LogEntry> build() {
    return ref.read(storageServiceProvider).loadEntries();
  }

  Future<void> add(LogEntry entry) async {
    state = [entry, ...state];
    await ref.read(storageServiceProvider).saveEntries(state);
  }

  Future<void> remove(String id) async {
    state = state.where((e) => e.id != id).toList();
    await ref.read(storageServiceProvider).saveEntries(state);
  }

  Future<void> clearForChild(String childId) async {
    state = state.where((e) => e.childId != childId).toList();
    await ref.read(storageServiceProvider).saveEntries(state);
  }

  /// Entries for a given child on a given local date (ignoring time).
  List<LogEntry> onDay(String childId, DateTime day) {
    return state
        .where((e) =>
            e.childId == childId &&
            e.at.year == day.year &&
            e.at.month == day.month &&
            e.at.day == day.day)
        .toList();
  }
}

/// Today's entries for the currently-active child.
final todayEntriesProvider = Provider.family<List<LogEntry>, String>((ref, childId) {
  final all = ref.watch(entriesProvider);
  final today = DateTime.now();
  return all
      .where((e) =>
          e.childId == childId &&
          e.at.year == today.year &&
          e.at.month == today.month &&
          e.at.day == today.day)
      .toList();
});

/// Returns current streak in days (consecutive days with at least 1 entry).
final streakProvider = Provider.family<int, String>((ref, childId) {
  final all = ref.watch(entriesProvider).where((e) => e.childId == childId).toList();
  if (all.isEmpty) return 0;
  final days = all
      .map((e) => DateTime(e.at.year, e.at.month, e.at.day))
      .toSet()
      .toList()
    ..sort((a, b) => b.compareTo(a));
  final today = DateTime.now();
  final todayKey = DateTime(today.year, today.month, today.day);
  // streak counts back from today OR yesterday if no entry today
  var cursor = days.first == todayKey
      ? todayKey
      : days.first == todayKey.subtract(const Duration(days: 1))
          ? todayKey.subtract(const Duration(days: 1))
          : null;
  if (cursor == null) return 0;
  var count = 0;
  final daySet = days.toSet();
  while (daySet.contains(cursor)) {
    count += 1;
    cursor = cursor!.subtract(const Duration(days: 1));
  }
  return count;
});
