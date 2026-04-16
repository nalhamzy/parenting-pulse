import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/data/milestones_catalog.dart';
import 'package:parenting_pulse/core/models/milestone.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';

final milestonesProvider =
    NotifierProvider<MilestonesNotifier, List<Milestone>>(MilestonesNotifier.new);

class MilestonesNotifier extends Notifier<List<Milestone>> {
  @override
  List<Milestone> build() {
    return ref.read(storageServiceProvider).loadMilestones();
  }

  Future<void> add(Milestone m) async {
    state = [...state, m];
    await ref.read(storageServiceProvider).saveMilestones(state);
  }

  Future<void> toggle(String id, {bool clear = false}) async {
    state = [
      for (final m in state)
        if (m.id == id)
          m.copyWith(
            achievedAt: clear ? null : (m.achieved ? null : DateTime.now()),
            clearAchievedAt: clear || m.achieved,
          )
        else
          m,
    ];
    await ref.read(storageServiceProvider).saveMilestones(state);
  }

  Future<void> remove(String id) async {
    state = state.where((m) => m.id != id).toList();
    await ref.read(storageServiceProvider).saveMilestones(state);
  }

  /// Ensures catalog milestones exist for a given child.
  /// Idempotent — safe to call whenever children change.
  Future<void> ensureCatalogFor(String childId) async {
    final existing = state.where((m) => m.childId == childId).toList();
    final existingTitles = existing.map((m) => m.title).toSet();
    final additions = <Milestone>[];
    for (final entry in kMilestoneCatalog) {
      final title = entry['title'] as String;
      if (existingTitles.contains(title)) continue;
      additions.add(Milestone(
        id: '${childId}_${title.hashCode}',
        childId: childId,
        title: title,
        category: entry['cat'] as String?,
        typicalAgeMonths: entry['age'] as int?,
      ));
    }
    if (additions.isEmpty) return;
    state = [...state, ...additions];
    await ref.read(storageServiceProvider).saveMilestones(state);
  }
}

final milestonesForChildProvider =
    Provider.family<List<Milestone>, String>((ref, childId) {
  final all = ref.watch(milestonesProvider);
  return all.where((m) => m.childId == childId).toList()
    ..sort((a, b) {
      final aAge = a.typicalAgeMonths ?? 9999;
      final bAge = b.typicalAgeMonths ?? 9999;
      return aAge.compareTo(bAge);
    });
});
