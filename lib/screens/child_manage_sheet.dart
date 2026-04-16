import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/child_profile.dart';
import 'package:parenting_pulse/providers/children_provider.dart';
import 'package:parenting_pulse/providers/milestones_provider.dart';

const _emojiChoices = ['🧒', '👶', '👧', '👦', '🧑', '🦁', '🐨', '🦊', '🌟', '🦋'];

class ChildManageSheet extends ConsumerStatefulWidget {
  final ChildProfile? editing;
  const ChildManageSheet({super.key, this.editing});

  @override
  ConsumerState<ChildManageSheet> createState() => _ChildManageSheetState();
}

class _ChildManageSheetState extends ConsumerState<ChildManageSheet> {
  late final TextEditingController _name;
  late DateTime _birth;
  late String _emoji;
  late int _color;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.editing?.name ?? '');
    _birth = widget.editing?.birthDate ??
        DateTime.now().subtract(const Duration(days: 365));
    _emoji = widget.editing?.emoji ?? '🧒';
    _color = widget.editing?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      lastDate: DateTime.now(),
      builder: (ctx, c) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.coral),
        ),
        child: c!,
      ),
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final notifier = ref.read(childrenProvider.notifier);
    if (widget.editing != null) {
      await notifier.update(widget.editing!.copyWith(
        name: name,
        birthDate: _birth,
        emoji: _emoji,
        colorIndex: _color,
      ));
    } else {
      final id = 'c${DateTime.now().millisecondsSinceEpoch}';
      await notifier.add(ChildProfile(
        id: id,
        name: name,
        birthDate: _birth,
        emoji: _emoji,
        colorIndex: _color,
      ));
      await ref.read(milestonesProvider.notifier).ensureCatalogFor(id);
    }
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
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: 18),
              Text(
                widget.editing == null ? 'Add a child' : 'Edit child',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _name,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Name',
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
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.outline),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cake_outlined,
                          color: AppTheme.coral, size: 22),
                      const SizedBox(width: 10),
                      Text(
                        'Birthday · ${DateFormat.yMMMMd().format(_birth)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Avatar',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final e in _emojiChoices)
                    GestureDetector(
                      onTap: () => setState(() => _emoji = e),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _emoji == e
                                ? AppTheme.coral
                                : AppTheme.outline,
                            width: _emoji == e ? 2 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(e, style: const TextStyle(fontSize: 24)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Color',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < 5; i++) _colorDot(i),
                ],
              ),
              const SizedBox(height: 24),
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
                  child: Text(
                    widget.editing == null ? 'Add child' : 'Save',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (widget.editing != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: AppTheme.mute),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Remove child?'),
                        content: Text(
                          'This will remove ${widget.editing!.name} and all '
                          'their logs & milestones from this device. '
                          'This cannot be undone.',
                        ),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel')),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.coral),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Remove'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref
                          .read(childrenProvider.notifier)
                          .remove(widget.editing!.id);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Remove child'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorDot(int i) {
    const gradients = [
      AppTheme.coralGradient,
      AppTheme.sageGradient,
      AppTheme.sunGradient,
      AppTheme.skyGradient,
      AppTheme.lilacGradient,
    ];
    final selected = _color == i;
    return GestureDetector(
      onTap: () => setState(() => _color = i),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppTheme.coral : Colors.transparent,
            width: 2,
          ),
        ),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: gradients[i],
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
