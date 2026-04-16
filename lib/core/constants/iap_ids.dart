/// Pricing follows the TinySteps blueprint: $3.99/mo, $29.99/yr (save 37%),
/// plus a Lifetime tier for users who prefer a one-and-done payment.
/// All product IDs must match App Store Connect + Google Play Console exactly.
class IapProductIds {
  // Auto-renewing subscriptions
  static const premiumMonthly = 'pp_premium_monthly';       // $3.99/mo
  static const premiumYearly = 'pp_premium_yearly';         // $29.99/yr
  // Non-consumable (one-time)
  static const premiumLifetime = 'pp_premium_lifetime';     // $49.99 lifetime

  static const subscriptionIds = <String>{
    premiumMonthly,
    premiumYearly,
  };
  static const nonConsumableIds = <String>{
    premiumLifetime,
  };
  static const all = <String>{
    premiumMonthly,
    premiumYearly,
    premiumLifetime,
  };
}
