import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/data/tips_data.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/ad_provider.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';
import 'package:parenting_pulse/widgets/common/soft_card.dart';

class TipsScreen extends ConsumerStatefulWidget {
  const TipsScreen({super.key});

  @override
  ConsumerState<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<TipsScreen> {
  String? _filter;

  void _showBonusTip() {
    final t = kTipsData[math.Random().nextInt(kTipsData.length)];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: AppTheme.sun, size: 20),
                SizedBox(width: 8),
                Text('BONUS TIP',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.sun,
                    )),
              ],
            ),
            const SizedBox(height: 10),
            Text(t['title']!,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(t['body']!,
                style: const TextStyle(
                  fontSize: 15, height: 1.5, color: AppTheme.ink,
                )),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                style: FilledButton.styleFrom(backgroundColor: AppTheme.coral),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text('Got it',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = {
      for (final t in kTipsData) t['category']!,
    }.toList()
      ..sort();

    final visible = _filter == null
        ? kTipsData
        : kTipsData.where((t) => t['category'] == _filter).toList();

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
            Text('PARENTING COACH',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.mute,
                )),
            const SizedBox(height: 4),
            Text('${kTipsData.length} daily tips',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            const Text(
              'Curated, bite-sized guidance from developmental psychology.',
              style: TextStyle(color: AppTheme.mute, height: 1.4),
            ),
            const SizedBox(height: 14),
            if (!ref.watch(isPremiumProvider)) ...[
              _BonusTipAdCard(onUnlocked: _showBonusTip),
              const SizedBox(height: 14),
            ],
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chip('All', _filter == null,
                      () => setState(() => _filter = null)),
                  for (final c in categories)
                    _chip(c, _filter == c,
                        () => setState(() => _filter = c)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final t in visible) ...[
              SoftCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _catColor(t['category']!)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            t['category']!.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w800,
                              color: _catColor(t['category']!),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(t['title']!,
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 6),
                    Text(
                      t['body']!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.ink,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppTheme.coral : AppTheme.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppTheme.coral : AppTheme.outline,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppTheme.ink,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

}

/// Gold "Watch ad → Bonus tip" card. Only rendered for non-premium users.
/// Silently shrinks when no rewarded ad is loaded so the UI never shows a
/// dead button.
class _BonusTipAdCard extends ConsumerStatefulWidget {
  final VoidCallback onUnlocked;
  const _BonusTipAdCard({required this.onUnlocked});

  @override
  ConsumerState<_BonusTipAdCard> createState() => _BonusTipAdCardState();
}

class _BonusTipAdCardState extends ConsumerState<_BonusTipAdCard> {
  bool _busy = false;

  Future<void> _watch() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ads = ref.read(adServiceProvider);
    await ads.showRewardedAd(
      onRewarded: widget.onUnlocked,
      onUnavailable: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ad not ready. Try again in a moment.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final hasAd = ref.watch(adServiceProvider).hasRewardedAd;
    if (!hasAd) return const SizedBox.shrink();
    return InkWell(
      onTap: _busy ? null : _watch,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.sun, AppTheme.sun.withValues(alpha: 0.85)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppTheme.sun.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.play_circle_fill_rounded,
                color: Colors.white, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _busy ? 'LOADING…' : 'UNLOCK A BONUS TIP',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Watch a short ad for a surprise coaching tip.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension _TipsScreenStateCatColor on _TipsScreenState {
  Color _catColor(String cat) {
    switch (cat) {
      case 'Connection':
        return AppTheme.coral;
      case 'Emotion Coaching':
        return AppTheme.lilac;
      case 'Praise':
        return AppTheme.sun;
      case 'Co-regulation':
        return AppTheme.sky;
      case 'Limits':
      case 'Boundaries':
        return AppTheme.sage;
      case 'Play':
        return AppTheme.coral;
      case 'Sleep':
        return AppTheme.sky;
      case 'Screens':
        return AppTheme.lilac;
      case 'Language':
        return AppTheme.sage;
      case 'Attention':
        return AppTheme.sun;
      case 'Transitions':
        return AppTheme.sky;
      case 'Self-care':
        return AppTheme.coral;
      case 'Curiosity':
        return AppTheme.lilac;
      case 'Routines':
        return AppTheme.sage;
      case 'Gratitude':
        return AppTheme.sun;
      case 'Siblings':
        return AppTheme.coral;
    }
    return AppTheme.mute;
  }
}
