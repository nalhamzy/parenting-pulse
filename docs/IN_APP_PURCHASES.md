# In-App Purchases — Parenting Pulse

## Products

| ID | Type | Price | Duration |
|---|---|---|---|
| `pp_premium_monthly` | Auto-Renewable Subscription | $3.99 | 1 month |
| `pp_premium_yearly` | Auto-Renewable Subscription | $29.99 | 1 year |
| `pp_premium_lifetime` | Non-Consumable | $49.99 | Lifetime |

All three grant the same unlocks. App stays ad-free for every tier (free + paid).

## Unlocks when premium is active

- Unlimited children (free tier caps at 1)
- Milestone photo attachments
- PDF export of growth/feeding/vaccine records
- Encrypted cloud backup (opt-in)
- Priority for new features

## App Store Connect setup

1. **App Store Connect → Features → Subscriptions**
   - Create Subscription Group: `Pulse+ Membership`.
   - Add subscriptions with the IDs above.
   - Localized names: `Pulse+ Monthly`, `Pulse+ Yearly`, `Pulse+ Lifetime`.
   - For `pp_premium_yearly`, enable "Introductory Offer" if you want a free trial later — leave off for v1.
2. **Features → In-App Purchases**
   - Create `pp_premium_lifetime` as Non-Consumable. Set price tier.
3. **Agreements, Tax, and Banking**
   - Must be active before submitting for review.
4. **App Privacy** — see `docs/store/APP_STORE.md`.

## Google Play Console setup

1. **Monetize → Products → Subscriptions**
   - Create `pp_premium_monthly`, `pp_premium_yearly`. Benefits live under one base plan group.
2. **Monetize → Products → In-app products**
   - Create `pp_premium_lifetime` as managed product.
3. **Licensing testers**: add your nalhamzy@gmail.com to the test account list so sandbox purchases do not charge.

## Testing

### iOS (sandbox)
1. Settings → App Store → Sandbox Account → sign in with a sandbox tester email.
2. Launch Parenting Pulse on device, open Settings → Upgrade to Pulse+.
3. Buy any tier. Purchase flow runs against sandbox — no card charged.
4. Restore works via "Restore purchases" at the bottom of the paywall.

### Android (internal testing)
1. Upload a signed AAB to Play Console Internal Testing track.
2. Add your email to the tester list.
3. Install via opt-in link, purchases run against Play Billing test mode.

## Code touchpoints

- Product IDs: `lib/core/constants/iap_ids.dart`
- Service: `lib/core/services/iap_service{,_mobile,_stub}.dart`
- State: `lib/core/models/premium_state.dart`
- Provider: `lib/providers/iap_provider.dart`
- Paywall UI: `lib/screens/paywall_screen.dart`
- Gate examples:
  - Dashboard "Add child" button blocks past 1 child for free users → opens paywall.
  - Settings "Add another child" has the same gate.

## Restoration

The paywall always shows a "Restore purchases" button. On iOS this runs StoreKit's restore; on Android this queries Play Billing. Both emit through `iap.onPurchaseSuccess` which activates premium via `premiumProvider.notifier.activate()`.

## Promotional codes

Subscription promo codes can be issued from App Store Connect (max 100 per quarter per subscription). Use them for blogger outreach + pediatrician referrals.
