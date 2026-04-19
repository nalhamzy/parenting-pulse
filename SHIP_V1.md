# Parenting Pulse — ship v1.0.0 punch list

Code-side is done. What's left is console work only you can do
(Apple / Google / AdMob / Codemagic web UIs). Full pipeline reference:
`C:\Users\PC\Documents\GitHub\Ideas\_pipeline\index.html`.

---

## Already done — don't redo

- [x] `codemagic.yaml` at repo root, bundle `com.nalhamzy.parentingPulse` ✓
  (`changes_not_sent_for_review` removed — it'd block the first release)
- [x] Upload keystore generated → `android/app/upload-keystore.jks`, committed
- [x] `android/key.properties` committed with generated 32-char password
- [x] Keystore un-ignored in both `.gitignore` files
- [x] `build.gradle.kts` wired to the release keystore
- [x] Icon regenerated with opaque source (`assets/icon/icon_source.png`) —
      no iOS alpha rejection
- [x] `AndroidManifest.xml` has `GADApplicationIdentifier` meta-data
      (currently Google's sample ID — swap for real after AdMob setup)
- [x] `Info.plist` has `GADApplicationIdentifier`, `SKAdNetworkItems`,
      `ITSAppUsesNonExemptEncryption=false`, all 4 iPad orientations
- [x] `lib/core/constants/ad_ids.dart` — banner + rewarded IDs (test IDs
      active until real prod IDs pasted)
- [x] `AdService` wired: banner above bottom nav (hidden for premium),
      rewarded "Unlock a Bonus Tip" gold card on Tips screen
- [x] IAP product IDs namespaced to
      `parentingpulse_premium_{monthly,yearly,lifetime}`
- [x] Local `flutter build appbundle --release` succeeds (45.4 MB AAB)
- [x] Store assets in `store_assets/` — all 22 at correct store dims:
      android 1080×2400, iOS 6.9" 1290×2796, iOS 6.5" 1284×2778,
      iPad 13" 2064×2752, feature_graphic 1024×500, icon-512
- [x] SEO listing copy ready in `store_assets/LISTING_COPY.md`

---

## 1. AdMob — create the two apps + 4 ad units

<https://apps.admob.com>

1. **Apps → Add app → Apple** → `Parenting Pulse iOS` → copy the
   **App ID** (`ca-app-pub-4401199263287951~XXXXXXXXXX`) and paste into
   `ios/Runner/Info.plist` under `GADApplicationIdentifier`.
2. **Apps → Add app → Android** → `Parenting Pulse Android` → copy the
   App ID into `android/app/src/main/AndroidManifest.xml` under
   `com.google.android.gms.ads.APPLICATION_ID`.
3. For each app create 2 ad units:
   - Name `Parenting Pulse Banner` — format Banner
   - Name `Parenting Pulse Rewarded` — format Rewarded
4. Paste the 4 unit IDs into `lib/core/constants/ad_ids.dart` under
   `_prodBanner*` and `_prodRewarded*`. Leave test IDs in place — the
   code automatically uses test IDs in debug builds.

Commit and push, then tag again.

---

## 2. Apple Developer — bundle ID + profile

<https://developer.apple.com/account/resources/identifiers/list>

1. **+ → App IDs → App** → Description `Parenting Pulse iOS`, Bundle ID
   explicit `com.nalhamzy.parentingPulse`, enable **In-App Purchase**,
   register.
2. <https://developer.apple.com/account/resources/profiles/list> → **+**
   → Distribution → App Store → pick your existing `Apple Distribution`
   cert → Profile Name `Parenting Pulse App Store` → Generate → download
   the `.mobileprovision`.
3. Upload the profile at Codemagic → Personal Account Settings → Code
   signing identities → iOS provisioning profiles.

---

## 3. App Store Connect — create the app

<https://appstoreconnect.apple.com/apps>

1. **+ New App** → iOS, Name `Parenting Pulse: Kid Journal` (from
   `store_assets/LISTING_COPY.md`), bundle `com.nalhamzy.parentingPulse`,
   SKU `parenting-pulse-ios-001`.
2. App Information → Category primary `Lifestyle`, secondary
   `Health & Fitness`. Age rating **4+**. **Made for Kids = NO.**
3. Paid Apps Agreement → **Active** (required for subscriptions).
4. Fill Name / Subtitle / Keywords / Description / Promo Text from
   `store_assets/LISTING_COPY.md`. Save as draft.
5. **Features → In-App Purchases and Subscriptions** → create 3 products
   using the IAP tables in the listing copy. Key difference from
   ChromaPulse: the **two subscriptions must share a Subscription Group**
   (name it `parentingpulse_premium`). The lifetime is a separate
   non-consumable.
6. Upload the 1290×2796 iOS screenshots + 2064×2752 iPad screenshots
   from `store_assets/ios/` and `store_assets/ipad/`.

---

## 4. Google Play Console — create app + first AAB

<https://play.google.com/console>

1. **Create app** → `Parenting Pulse: Kid Journal`, en-US, app (not game),
   free. **Designed for Families: NO.**
2. Fill the Main store listing using `store_assets/LISTING_COPY.md`.
   Upload screenshots from `store_assets/android/` + feature graphic +
   icon-512.
3. **App content** → privacy policy URL, ads = yes, target audience
   13+ AND 18+ (parenting app = adult audience), data safety form.
4. **Monetize → Subscriptions** → create the two monthly/yearly tiers
   from the listing copy. **Monetize → In-app products** → create the
   lifetime.
5. **Internal testing → Create new release** → drag
   `build/app/outputs/bundle/release/app-release.aab` → enroll in Play
   App Signing → rollout.
6. **Users and permissions → Invite new users** → email
   `codemagic@rhyme-aa29b.iam.gserviceaccount.com` → Release manager
   role for Parenting Pulse.

---

## 5. Codemagic — add the app

<https://codemagic.io/apps>

1. **Add application** → GitHub → select the parenting_pulse repo.
2. Settings → switch build config from Workflow Editor to
   **codemagic.yaml**.
3. Verify 3 workflows detected: `release-both`, `ios-release`,
   `android-release`.
4. No credentials to paste — team-level `admin` integration and
   `google_play` env group are already in place from other apps.

---

## 6. Tag and ship

```bash
cd C:/Users/PC/Documents/GitHub/parenting_pulse
git tag v1.0.0
git push origin master --tags
```

Codemagic runs `release-both` on the `v*` tag — IPA to TestFlight,
AAB to Play Production (draft). ~20 min.

---

## 7. After the green build

- **iOS:** ASC → TestFlight → once build appears, attach to version
  1.0.0 → attach all 3 IAPs on the version page under "In-App Purchases
  and Subscriptions" → Submit for Review (1–3 days).
- **Android:** Play Console → Production → Promote from Internal
  testing → rollout (2–7 days for first review).

---

## Rollback / re-build

If Codemagic fails, bump the build number and re-tag:

```bash
# pubspec.yaml: version: 1.0.0+2
git commit -am "Fix"
git tag v1.0.0-2
git push origin master --tags
```

Never re-push the same tag — both stores reject duplicate build numbers.
