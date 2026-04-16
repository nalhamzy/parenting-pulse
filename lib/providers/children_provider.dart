import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/models/child_profile.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';

/// Holds child profiles + the currently-active child id.
final childrenProvider =
    NotifierProvider<ChildrenNotifier, ChildrenState>(ChildrenNotifier.new);

class ChildrenState {
  final List<ChildProfile> all;
  final String? activeId;

  const ChildrenState({this.all = const [], this.activeId});

  ChildProfile? get active {
    if (all.isEmpty) return null;
    if (activeId == null) return all.first;
    return all.firstWhere((c) => c.id == activeId, orElse: () => all.first);
  }

  ChildrenState copyWith({List<ChildProfile>? all, String? activeId, bool clearActive = false}) =>
      ChildrenState(
        all: all ?? this.all,
        activeId: clearActive ? null : (activeId ?? this.activeId),
      );
}

class ChildrenNotifier extends Notifier<ChildrenState> {
  @override
  ChildrenState build() {
    final storage = ref.read(storageServiceProvider);
    return ChildrenState(
      all: storage.loadChildren(),
      activeId: storage.activeChildId,
    );
  }

  Future<void> add(ChildProfile child) async {
    final next = [...state.all, child];
    state = state.copyWith(
      all: next,
      activeId: state.activeId ?? child.id,
    );
    final storage = ref.read(storageServiceProvider);
    await storage.saveChildren(next);
    await storage.setActiveChildId(state.activeId);
  }

  Future<void> update(ChildProfile child) async {
    final next = state.all.map((c) => c.id == child.id ? child : c).toList();
    state = state.copyWith(all: next);
    await ref.read(storageServiceProvider).saveChildren(next);
  }

  Future<void> remove(String id) async {
    final next = state.all.where((c) => c.id != id).toList();
    final newActive = state.activeId == id
        ? (next.isNotEmpty ? next.first.id : null)
        : state.activeId;
    state = ChildrenState(all: next, activeId: newActive);
    final storage = ref.read(storageServiceProvider);
    await storage.saveChildren(next);
    await storage.setActiveChildId(newActive);
  }

  Future<void> setActive(String id) async {
    state = state.copyWith(activeId: id);
    await ref.read(storageServiceProvider).setActiveChildId(id);
  }
}
