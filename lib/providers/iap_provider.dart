import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parenting_pulse/core/models/premium_state.dart';
import 'package:parenting_pulse/core/services/iap_service.dart';
import 'package:parenting_pulse/providers/storage_provider.dart';

final iapServiceProvider = Provider<IapService>((ref) {
  throw UnimplementedError('iapServiceProvider must be overridden in main');
});

/// Persisted premium state. Mutates on verified purchase callbacks wired
/// up in [ParentingPulseApp].initState.
final premiumProvider =
    NotifierProvider<PremiumNotifier, PremiumState>(PremiumNotifier.new);

class PremiumNotifier extends Notifier<PremiumState> {
  @override
  PremiumState build() => ref.read(storageServiceProvider).loadPremium();

  Future<void> activate(String productId) async {
    state = state.copyWith(
      activeProductId: productId,
      activatedAt: DateTime.now(),
    );
    await ref.read(storageServiceProvider).savePremium(state);
  }

  Future<void> clear() async {
    state = const PremiumState();
    await ref.read(storageServiceProvider).savePremium(state);
  }
}

/// Sugar: boolean for gating features in widgets.
final isPremiumProvider = Provider<bool>(
  (ref) => ref.watch(premiumProvider).isPremium,
);

/// Async loader for store-priced products; used by the paywall.
final iapProductsProvider = FutureProvider<List<IapProduct>>((ref) {
  return ref.read(iapServiceProvider).loadProducts();
});
