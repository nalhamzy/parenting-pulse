import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parenting_pulse/core/models/child_profile.dart';
import 'package:parenting_pulse/core/models/log_entry.dart';
import 'package:parenting_pulse/core/models/milestone.dart';
import 'package:parenting_pulse/core/models/premium_state.dart';

/// Simple key-value JSON storage over SharedPreferences.
/// Keeps everything local-first — a warm, private parenting journal.
class StorageService {
  static const _kChildren = 'pp_children';
  static const _kEntries = 'pp_entries';
  static const _kMilestones = 'pp_milestones';
  static const _kOnboardedAt = 'pp_onboarded_at';
  static const _kActiveChild = 'pp_active_child';
  static const _kDailyTipSeed = 'pp_tip_seed_date';
  static const _kDailyTipIndex = 'pp_tip_index';
  static const _kPremium = 'pp_premium';

  final SharedPreferences _prefs;
  StorageService(this._prefs);

  // children
  List<ChildProfile> loadChildren() {
    final raw = _prefs.getString(_kChildren);
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => ChildProfile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveChildren(List<ChildProfile> children) async {
    await _prefs.setString(
      _kChildren,
      jsonEncode(children.map((c) => c.toJson()).toList()),
    );
  }

  // entries
  List<LogEntry> loadEntries() {
    final raw = _prefs.getString(_kEntries);
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => LogEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveEntries(List<LogEntry> entries) async {
    await _prefs.setString(
      _kEntries,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  // milestones
  List<Milestone> loadMilestones() {
    final raw = _prefs.getString(_kMilestones);
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Milestone.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveMilestones(List<Milestone> m) async {
    await _prefs.setString(
      _kMilestones,
      jsonEncode(m.map((e) => e.toJson()).toList()),
    );
  }

  // misc
  DateTime? get onboardedAt {
    final s = _prefs.getString(_kOnboardedAt);
    return s == null ? null : DateTime.tryParse(s);
  }

  Future<void> setOnboardedNow() async {
    await _prefs.setString(_kOnboardedAt, DateTime.now().toIso8601String());
  }

  String? get activeChildId => _prefs.getString(_kActiveChild);
  Future<void> setActiveChildId(String? id) async {
    if (id == null) {
      await _prefs.remove(_kActiveChild);
    } else {
      await _prefs.setString(_kActiveChild, id);
    }
  }

  // daily tip index rotates once per local day
  String? get tipSeedDate => _prefs.getString(_kDailyTipSeed);
  int get tipIndex => _prefs.getInt(_kDailyTipIndex) ?? 0;
  Future<void> setTip(String seedDate, int idx) async {
    await _prefs.setString(_kDailyTipSeed, seedDate);
    await _prefs.setInt(_kDailyTipIndex, idx);
  }

  // premium
  PremiumState loadPremium() {
    final raw = _prefs.getString(_kPremium);
    if (raw == null) return const PremiumState();
    try {
      return PremiumState.decode(raw);
    } catch (_) {
      return const PremiumState();
    }
  }

  Future<void> savePremium(PremiumState p) =>
      _prefs.setString(_kPremium, p.encode());
}
