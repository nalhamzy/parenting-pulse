import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/log_entry.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/entries_provider.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';
import 'package:parenting_pulse/providers/reflection_provider.dart';
import 'package:parenting_pulse/screens/paywall_screen.dart';

/// Nightly reflection prompt. 3-tap max:
///   1. Pick mood (1-5)
///   2. Optional: one-line win
///   3. Optional: one-line challenge
///   → Save + done
class ReflectionScreen extends ConsumerStatefulWidget {
  const ReflectionScreen({super.key});

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen> {
  int? _mood;
  final _winCtrl = TextEditingController();
  final _challengeCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _winCtrl.dispose();
    _challengeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final children = ref.watch(childrenProvider);
    final active = children.active;

    if (active == null) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          backgroundColor: AppTheme.bg,
          elevation: 0,
          leading: const CloseButton(),
        ),
        body: const Center(
          child: Text('Add a child first to log reflections.'),
        ),
      );
    }

    final existingToday = ref.watch(todayReflectionProvider(active.id));
    final reflectionStreak = ref.watch(reflectionStreakProvider(active.id));

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        elevation: 0,
        leading: const CloseButton(),
        title: const Text(
          'Evening Reflection',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ResponsiveContentBox(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              context.s(20),
              context.s(12),
              context.s(20),
              context.s(40),
            ),
            child: existingToday != null
                ? _AlreadyLogged(
                    entry: existingToday,
                    streak: reflectionStreak,
                    onDone: () => Navigator.of(context).maybePop(),
                  )
                : _ReflectionForm(
                    mood: _mood,
                    winCtrl: _winCtrl,
                    challengeCtrl: _challengeCtrl,
                    streak: reflectionStreak,
                    saving: _saving,
                    onMoodPick: (m) => setState(() => _mood = m),
                    onSave: () => _save(active.id),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _save(String childId) async {
    if (_mood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a mood first.')),
      );
      return;
    }
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();

    final entry = LogEntry(
      id: 'r${DateTime.now().microsecondsSinceEpoch}',
      childId: childId,
      at: DateTime.now(),
      kind: LogKind.reflection,
      rating: _mood,
      win: _winCtrl.text.trim().isEmpty ? null : _winCtrl.text.trim(),
      challenge:
          _challengeCtrl.text.trim().isEmpty ? null : _challengeCtrl.text.trim(),
    );

    await ref.read(entriesProvider.notifier).add(entry);
    if (!mounted) return;
    setState(() => _saving = false);

    final streak = ref.read(reflectionStreakProvider(childId));
    // Surface paywall after 7-day reflection streak for non-premium users.
    final isPremium = ref.read(isPremiumProvider);
    if (!isPremium && streak >= 7) {
      if (mounted) {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => const PaywallScreen(),
        ));
      }
      return;
    }
    if (mounted) Navigator.of(context).maybePop();
  }
}

// ---------------------------------------------------------------------------
// Form UI
// ---------------------------------------------------------------------------

class _ReflectionForm extends StatelessWidget {
  final int? mood;
  final TextEditingController winCtrl;
  final TextEditingController challengeCtrl;
  final int streak;
  final bool saving;
  final void Function(int) onMoodPick;
  final VoidCallback onSave;

  const _ReflectionForm({
    required this.mood,
    required this.winCtrl,
    required this.challengeCtrl,
    required this.streak,
    required this.saving,
    required this.onMoodPick,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Streak badge
        if (streak > 0)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.lilac.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$streak-day reflection streak',
              style: const TextStyle(
                color: AppTheme.lilac,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text(
          'How did today feel?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text(
          'One honest tap. No pressure.',
          style: TextStyle(color: AppTheme.mute, fontSize: 14),
        ),
        const SizedBox(height: 20),
        // Mood selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (i) {
            final m = i + 1;
            final selected = mood == m;
            return GestureDetector(
              onTap: () => onMoodPick(m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: selected
                      ? AppTheme.moodColors[i].withValues(alpha: 0.25)
                      : AppTheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? AppTheme.moodColors[i]
                        : AppTheme.outline,
                    width: selected ? 2.5 : 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  AppTheme.moodEmojis[i],
                  style: TextStyle(fontSize: selected ? 28 : 22),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 28),
        const Text(
          'One win today? (optional)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: winCtrl,
          maxLines: 2,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'e.g. Stayed calm during the meltdown.',
            filled: true,
            fillColor: AppTheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: AppTheme.lilac, width: 1.5),
            ),
            counterStyle: const TextStyle(color: AppTheme.mute, fontSize: 11),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'One challenge? (optional)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: challengeCtrl,
          maxLines: 2,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'e.g. Screen time went too long.',
            filled: true,
            fillColor: AppTheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: AppTheme.lilac, width: 1.5),
            ),
            counterStyle: const TextStyle(color: AppTheme.mute, fontSize: 11),
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.lilac,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: saving ? null : onSave,
            child: saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.4,
                    ),
                  )
                : const Text(
                    'Save reflection',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Already-logged state
// ---------------------------------------------------------------------------

class _AlreadyLogged extends StatelessWidget {
  final LogEntry entry;
  final int streak;
  final VoidCallback onDone;

  const _AlreadyLogged({
    required this.entry,
    required this.streak,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.lilac.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(22),
            border:
                Border.all(color: AppTheme.lilac.withValues(alpha: 0.30)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entry.rating != null
                        ? AppTheme.moodEmojis[
                            (entry.rating! - 1).clamp(0, 4)]
                        : '🌙',
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Reflection saved',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.lilac,
                          ),
                        ),
                        if (streak > 0)
                          Text(
                            '$streak-day streak',
                            style: const TextStyle(
                              color: AppTheme.mute,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (entry.win != null) ...[
                const SizedBox(height: 14),
                const Text('Win',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.sage,
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(entry.win!,
                    style: const TextStyle(fontSize: 14, height: 1.4)),
              ],
              if (entry.challenge != null) ...[
                const SizedBox(height: 10),
                const Text('Challenge',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.coral,
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(entry.challenge!,
                    style: const TextStyle(fontSize: 14, height: 1.4)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.lilac,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onDone,
            child: const Text(
              'Done',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
