import 'iap_service_stub.dart'
    if (dart.library.io) 'iap_service_mobile.dart';

/// Platform-aware IAP facade.
/// Android/iOS → real `in_app_purchase` integration.
/// Web/desktop → no-op stub so the app builds everywhere.
abstract class IapService {
  factory IapService() => createIapService();

  Future<void> initialize();

  /// Emits when any verified purchase completes.
  /// Handler receives the productId.
  set onPurchaseSuccess(void Function(String productId) handler);

  /// Fetch ProductDetails for display.
  /// Returns [] on non-mobile or on error.
  Future<List<IapProduct>> loadProducts();

  /// Kick off a purchase flow.
  Future<bool> buy(String productId);

  /// Restore non-consumable + subscription purchases.
  Future<void> restore();

  /// Whether a given product is currently active (server-verified).
  bool isActive(String productId);
}

class IapProduct {
  final String id;
  final String title;
  final String description;
  final String price;       // localized currency string
  final double rawPrice;
  final String currencyCode;

  const IapProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.rawPrice,
    required this.currencyCode,
  });
}
