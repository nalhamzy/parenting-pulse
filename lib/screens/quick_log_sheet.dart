import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/log_entry.dart';
import 'package:parenting_pulse/providers/entries_provider.dart';

class QuickLogSheet extends ConsumerStatefulWidget {
  final String childId;
  final LogKind initialKind;
  const QuickLogSheet(
      {super.key, required this.childId, required this.initialKind});

  @override
  ConsumerState<QuickLogSheet> createState() => _QuickLogSheetState();
}

class _QuickLogSheetState extends ConsumerState<QuickLogSheet> {
  late LogKind _kind;
  int? _rating;
  final TextEditingController _minutes = TextEditingController();
  final TextEditingController _label = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind;
  }

  @override
  void dispose() {
    _minutes.dispose();
    _label.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    HapticFeedback.mediumImpact();
    final entry = LogEntry(
      id: 'e${DateTime.now().microsecondsSinceEpoch}',
      childId: widget.childId,
      at: DateTime.now(),
      kind: _kind,
      rating: _rating,
      minutes: int.tryParse(_minutes.text),
      label: _label.text.trim().isEmpty ? null : _label.text.trim(),
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );
    await ref.read(entriesProvider.notifier).add(entry);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context);
    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppTheme.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.outline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Quick log',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              _kindPicker(),
              const SizedBox(height: 20),
              if (_kind == LogKind.mood) _moodPicker(),
              if (_kind == LogKind.sleep ||
                  _kind == LogKind.screen ||
                  _kind == LogKind.activity)
                _minutesField(),
              if (_kind == LogKind.meal) _mealRating(),
              if (_kind == LogKind.winWithParent) _winPicker(),
              const SizedBox(height: 14),
              TextField(
                controller: _label,
                decoration: _decoration('Tag · e.g. Park, Dinner'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                maxLines: 3,
                decoration: _decoration('Note (optional)'),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.coral,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _save,
                  child: const Text(
                    'Save log',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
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
          borderSide: const BorderSide(color: AppTheme.coral, width: 2),
        ),
      );

  Widget _kindPicker() {
    const order = LogKind.values;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: order.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final k = order[i];
          final selected = _kind == k;
          return GestureDetector(
            onTap: () => setState(() => _kind = k),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppTheme.coral : AppTheme.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected ? AppTheme.coral : AppTheme.outline,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _kindLabel(k),
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _kindLabel(LogKind k) {
    switch (k) {
      case LogKind.mood:
        return 'Mood';
      case LogKind.sleep:
        return 'Sleep';
      case LogKind.meal:
        return 'Meal';
      case LogKind.screen:
        return 'Screen';
      case LogKind.activity:
        return 'Activity';
      case LogKind.note:
        return 'Note';
      case LogKind.winWithParent:
        return 'Connection win';
      case LogKind.reflection:
        return 'Evening reflection';
    }
  }

  Widget _moodPicker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(5, (i) {
        final val = i + 1;
        final selected = _rating == val;
        return GestureDetector(
          onTap: () => setState(() => _rating = val),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: selected
                  ? AppTheme.moodColors[i].withValues(alpha: 0.18)
                  : AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? AppTheme.moodColors[i]
                    : AppTheme.outline,
                width: selected ? 2 : 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(AppTheme.moodEmojis[i],
                style: const TextStyle(fontSize: 26)),
          ),
        );
      }),
    );
  }

  Widget _minutesField() {
    return TextField(
      controller: _minutes,
      keyboardType: TextInputType.number,
      decoration: _decoration('Minutes'),
    );
  }

  Widget _mealRating() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('How did they eat?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        _moodPicker(),
      ],
    );
  }

  Widget _winPicker() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.sage.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.favorite, color: AppTheme.sage),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'A win is any moment of genuine connection — '
              'shared laughter, reading together, a real conversation.',
              style: TextStyle(color: AppTheme.ink, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
