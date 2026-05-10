import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/constants/iap_ids.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/services/iap_service.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';
import 'package:parenting_pulse/providers/iap_provider.dart';

/// TinySteps blueprint paywall — zero dark patterns, clear cancel terms,
/// emphasizes the trust points that matter to parents.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String _selected = IapProductIds.premiumYearly; // default to yearly (best value)
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(isPremiumProvider);
    final productsAsync = ref.watch(iapProductsProvider);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: ResponsiveContentBox(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              context.s(20),
              context.s(18),
              context.s(20),
              context.s(40),
            ),
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 28),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(height: 4),
              _Hero(),
              const SizedBox(height: 22),
              if (isPremium)
                _AlreadyPremium(
                  onDone: () => Navigator.of(context).maybePop(),
                )
              else ...[
                const _PerksList(),
                const SizedBox(height: 20),
                productsAsync.when(
                  data: (products) => _ProductPicker(
                    products: products,
                    selected: _selected,
                    onSelect: (id) => setState(() => _selected = id),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(color: AppTheme.coral),
                    ),
                  ),
                  error: (_, _) => _ProductPicker(
                    products: _fallbackProducts,
                    selected: _selected,
                    onSelect: (id) => setState(() => _selected = id),
                  ),
                ),
                const SizedBox(height: 18),
                _ContinueButton(
                  busy: _busy,
                  onTap: () => _handleBuy(_selected),
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: AppTheme.mute),
                    onPressed: _handleRestore,
                    child: const Text('Restore purchases',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 8),
                const _FinePrint(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleBuy(String productId) async {
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    final iap = ref.read(iapServiceProvider);
    final ok = await iap.buy(productId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      _showError('Couldn\'t start checkout. Please try again.');
    }
    // Success comes through iap.onPurchaseSuccess in app.dart, which
    // activates premium in the provider; that triggers a rebuild here.
  }

  Future<void> _handleRestore() async {
    HapticFeedback.selectionClick();
    await ref.read(iapServiceProvider).restore();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restored purchases (if any).')),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppTheme.coral),
    );
  }

  /// Used when store calls haven't resolved (e.g. desktop) so the UI still
  /// shows the three tiers with the marketed prices.
  static const List<IapProduct> _fallbackProducts = [
    IapProduct(
      id: IapProductIds.premiumMonthly,
      title: 'Pulse+ Monthly',
      description: 'Billed monthly. Cancel anytime.',
      price: '\$3.99/mo',
      rawPrice: 3.99,
      currencyCode: 'USD',
    ),
    IapProduct(
      id: IapProductIds.premiumYearly,
      title: 'Pulse+ Yearly',
      description: 'Billed yearly. Save 37% vs monthly.',
      price: '\$29.99',
      rawPrice: 29.99,
      currencyCode: 'USD',
    ),
    IapProduct(
      id: IapProductIds.premiumLifetime,
      title: 'Pulse+ Lifetime',
      description: 'One-time payment. Keep forever.',
      price: '\$49.99',
      rawPrice: 49.99,
      currencyCode: 'USD',
    ),
  ];
}

class _Hero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.coral.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'PULSE+',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w900,
              color: AppTheme.coral,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Unlock the full\nparenting picture',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppTheme.ink,
                height: 1.1,
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'One calm, science-backed companion. No ads. No trackers. '
          'Your family\'s story stays yours.',
          style: TextStyle(color: AppTheme.mute, height: 1.4, fontSize: 15),
        ),
      ],
    );
  }
}

class _PerksList extends StatelessWidget {
  const _PerksList();

  @override
  Widget build(BuildContext context) {
    const perks = [
      ('🚫', 'Ad-free experience', 'No banners, no interruptions — just you and your parenting journey.'),
      ('👶', 'Unlimited children', 'Track twins, siblings, fosters — as many as your family needs.'),
      ('📄', 'Pediatrician-ready PDFs', 'Export growth, vaccines, and feeding in one clean doctor-visit report.'),
      ('📈', 'Advanced mood trends', 'Weekly mood + sleep + routine patterns that catch what eyeballs miss.'),
    ];
    return Column(
      children: [
        for (final p in perks) _PerkRow(emoji: p.$1, title: p.$2, body: p.$3),
      ],
    );
  }
}

class _PerkRow extends StatelessWidget {
  final String emoji;
  final String title;
  final String body;
  const _PerkRow({required this.emoji, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.coral.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 2),
                Text(body,
                    style: const TextStyle(
                        color: AppTheme.mute, fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductPicker extends StatelessWidget {
  final List<IapProduct> products;
  final String selected;
  final void Function(String) onSelect;

  const _ProductPicker({
    required this.products,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final order = <String>[
      IapProductIds.premiumYearly,
      IapProductIds.premiumLifetime,
      IapProductIds.premiumMonthly,
    ];
    final sorted = [
      for (final id in order)
        products.firstWhere(
          (p) => p.id == id,
          orElse: () => _PaywallScreenState._fallbackProducts
              .firstWhere((p) => p.id == id),
        ),
    ];
    return Column(
      children: [
        for (final p in sorted)
          _ProductTile(
            product: p,
            selected: selected == p.id,
            onTap: () => onSelect(p.id),
          ),
      ],
    );
  }
}

class _ProductTile extends StatelessWidget {
  final IapProduct product;
  final bool selected;
  final VoidCallback onTap;
  const _ProductTile({
    required this.product,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isYearly = product.id == IapProductIds.premiumYearly;
    final isLifetime = product.id == IapProductIds.premiumLifetime;
    final badge = isYearly
        ? 'BEST VALUE'
        : isLifetime
            ? 'PAY ONCE'
            : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected
            ? AppTheme.coral.withValues(alpha: 0.10)
            : AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? AppTheme.coral : AppTheme.outline,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppTheme.coral : AppTheme.surface,
                    border: Border.all(
                      color: selected ? AppTheme.coral : AppTheme.outline,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check,
                          color: Colors.white, size: 16)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            product.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.coral,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badge,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.description,
                        style: const TextStyle(
                            color: AppTheme.mute, fontSize: 12),
                      ),
                      if (product.id == IapProductIds.premiumMonthly) ...[
                        const SizedBox(height: 3),
                        const Text(
                          '7-day free trial, then \$3.99/mo. Auto-renews. '
                          'Cancel anytime in App Store / Play Store settings.',
                          style: TextStyle(
                            color: AppTheme.coral,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  product.price,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    color: AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onTap;
  const _ContinueButton({required this.busy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppTheme.coral,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: busy ? null : onTap,
        child: busy
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.4,
                ),
              )
            : const Text(
                'Continue',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
      ),
    );
  }
}

class _FinePrint extends StatelessWidget {
  const _FinePrint();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Text(
        'Subscriptions renew automatically until cancelled in your App Store '
        'or Play Store settings. Lifetime is a one-time purchase. '
        'You can restore purchases on any device signed in to the same store account.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppTheme.mute,
          fontSize: 11.5,
          height: 1.5,
        ),
      ),
    );
  }
}

class _AlreadyPremium extends StatelessWidget {
  final VoidCallback onDone;
  const _AlreadyPremium({required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.sage.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.sage.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  gradient: AppTheme.sageGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.favorite,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Pulse+ is active',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.sage,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Thanks for supporting an ad-free, privacy-first parenting app. '
            'Every premium feature is unlocked.',
            style: TextStyle(color: AppTheme.ink, height: 1.4, fontSize: 14),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.sage,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onDone,
              child: const Text(
                'Back to app',
                style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
