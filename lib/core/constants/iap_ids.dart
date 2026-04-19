/// Pricing follows the TinySteps blueprint: $3.99/mo, $29.99/yr (save 37%),
/// plus a Lifetime tier for users who prefer a one-and-done payment.
/// All product IDs must match App Store Connect + Google Play Console exactly.
class IapProductIds {
  // Namespaced because Apple team-scopes product IDs — Color Chaos / Drift
  // already claim generic names like premium_monthly in the same team.
  // Auto-renewing subscriptions
  static const premiumMonthly = 'parentingpulse_premium_monthly';   // $3.99/mo
  static const premiumYearly = 'parentingpulse_premium_yearly';     // $29.99/yr
  // Non-consumable (one-time)
  static const premiumLifetime = 'parentingpulse_premium_lifetime'; // $49.99 lifetime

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
