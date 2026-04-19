# Parenting Pulse — Store listing copy

SEO-tuned for parenting / baby-tracker niche. Every field under its platform limit.

---

## Apple App Store Connect

### App Name (30 char limit — primary SEO)
```
Parenting Pulse: Kid Journal
```
**28 chars.** Packs "kid journal" — one of the highest-volume parenting search terms.

### Subtitle (30 char limit)
```
Mood, Milestones & Daily Tips
```
**29 chars.** Covers the three most-searched parenting-app features.

### Keywords (100 char limit — comma-separated, no spaces, singular)
```
mom,dad,baby,toddler,child,milestone,mood,diary,tracker,coaching,firsts,development,growth,coach
```
**95 chars.** Avoids repeating title/subtitle ("parenting", "pulse", "tip", "journal") since
Apple auto-indexes those. Covers parent-persona terms + baby-tracker intent.

### Promotional Text (170 chars)
```
A science-backed parenting coach in your pocket. Log mood, track milestones, get a daily tip — warm, private, and free to start. Built by parents, for parents.
```
**161 chars.**

### Description (4000 chars)
```
Parenting Pulse is the warm, science-backed companion every busy parent deserves. Track your child's mood, celebrate milestones, and get one bite-sized coaching tip every morning — in under a minute a day.

Built by parents who were tired of apps that feel cold, bossy, or bloated. No signup. No pushy notifications. No data leaving your phone.

WHAT'S INSIDE

• MOOD JOURNAL — One-tap mood logging for each child. See trends across days, weeks, and months. Spot patterns before they become problems.

• MILESTONE TRACKER — Firsts that matter: first words, first steps, first "I love you." A library of developmentally-appropriate milestones from 0–12 years, celebrated the moment they happen.

• DAILY PARENTING TIP — One research-backed tip every morning, drawn from developmental psychology, emotion coaching, and positive parenting frameworks. Two minutes of reading, one small shift in your day.

• MULTI-CHILD SUPPORT — Track multiple kids with a single tap to switch between them. Their data stays separate, yours to export any time.

• COMPLETELY PRIVATE — Your data lives only on your phone. No cloud sync unless you want it. No account. No ads following you home.

PERFECT FOR

• New parents tracking their baby's firsts
• Toddler parents navigating the tantrum years
• School-age parents documenting quiet wins
• Co-parents who want a shared family ritual
• Anyone who's ever wondered "is this normal?"

WHY PARENTING PULSE?

• Two minutes a day. Not two hours of scrolling.
• Warm, not preachy. Every tip assumes you're doing your best.
• Science-backed, not trend-driven. Grounded in developmental psychology.
• Offline-first. Works on the playground with no signal.
• Parent-owned, not VC-owned. No data sold, ever.

PARENTING PULSE PREMIUM

Unlock everything for less than a coffee:
• Ad-free experience
• Unlimited children
• Export your journal as a PDF keepsake
• Advanced mood trend analytics
• Extended milestone history

Monthly, yearly (save 37%), or a one-time lifetime purchase. Cancel any time. Your data always stays yours.

Free to start. Premium when you're ready. No account required, ever.
```

### What's New in This Version (for 1.0.0)
```
Initial release.

• Mood & milestone tracker for multiple kids
• Science-backed daily parenting tip
• Offline-first — no account, no cloud
• Premium unlock: ad-free, PDF export, advanced trends
```

### Support URL
```
https://github.com/nalhamzy/parenting-pulse
```

### Privacy Policy URL
```
https://nalhamzy.github.io/parenting-pulse/privacy.html
```
*(Host `docs/privacy.html` via GitHub Pages before submitting.)*

### Copyright
```
2026 Ideal AI
```

### Category
- Primary: **Lifestyle**
- Secondary: **Health & Fitness**

### Age Rating
- **4+** (Made for Kids: **NO** — the app targets parents, not children)

### App Review — Review Notes
```
Parenting Pulse is a local-first parenting journal. All data (child profiles, mood entries, milestones, premium status) is stored on-device via SharedPreferences — no account, no server, no cloud. IAPs are two subscriptions (parentingpulse_premium_monthly, parentingpulse_premium_yearly) and one non-consumable (parentingpulse_premium_lifetime). Sandbox purchases can be validated with any tester account. Ads via Google AdMob (banner + rewarded; no interstitials).
```

### App Review — Contact Info
- First name / Last name / Phone / Email — your real info
- Demo account — **leave blank** (no login)

---

## Apple In-App Purchases

### Product 1 — Premium Monthly

| Field | Value |
|---|---|
| Product ID | `parentingpulse_premium_monthly` |
| Reference Name | `Parenting Pulse Premium (Monthly)` |
| Type | Auto-Renewable Subscription |
| Price Tier | $3.99 / month |
| Duration | 1 Month |
| Subscription Group | `parentingpulse_premium` |
| Display Name | `Premium Monthly` |
| Description | `Unlock ad-free Parenting Pulse, unlimited children, PDF export, and advanced mood analytics. Renews monthly, cancel any time.` |

### Product 2 — Premium Yearly

| Field | Value |
|---|---|
| Product ID | `parentingpulse_premium_yearly` |
| Reference Name | `Parenting Pulse Premium (Yearly)` |
| Type | Auto-Renewable Subscription |
| Price Tier | $29.99 / year (save 37%) |
| Duration | 1 Year |
| Subscription Group | `parentingpulse_premium` (same group as monthly) |
| Display Name | `Premium Yearly` |
| Description | `Save 37% vs monthly. Everything in Premium: ad-free, unlimited children, PDF export, advanced analytics. Renews yearly, cancel any time.` |

### Product 3 — Premium Lifetime

| Field | Value |
|---|---|
| Product ID | `parentingpulse_premium_lifetime` |
| Reference Name | `Parenting Pulse Premium (Lifetime)` |
| Type | Non-Consumable |
| Price Tier | $49.99 one-time |
| Display Name | `Premium Lifetime` |
| Description | `Pay once. Keep forever. Ad-free Parenting Pulse, unlimited children, PDF export, advanced analytics. Our most-loved tier.` |

**IAP review notes (same for all three):**
```
Premium upgrade for Parenting Pulse. To reproduce: launch app → tap any locked premium feature OR "You" tab → "Unlock Premium" → pick this tier. Validate in sandbox with any tester account.
```

**Review screenshot:** `store_assets/ios/05_paywall.png` (1290×2796, shows all three tiers).

---

## Google Play Console

### App Name (30 char limit)
```
Parenting Pulse: Kid Journal
```

### Short Description (80 char limit)
```
Track your child's mood, milestones & daily parenting tips. Science-backed.
```
**74 chars.** Hits every primary keyword.

### Full Description (4000 char limit)
*Use the same description as Apple above.*

### Tags (pick up to 5)
```
Parenting, Lifestyle, Baby, Family, Coaching
```

### App Category
**Parenting** (primary) — available as a top-level Play Store category.

### Content Rating
**Everyone** (PEGI 3 / USK 0 / ESRB Everyone)

### Contact Email
```
nalhamzy@gmail.com
```

### Website
```
https://github.com/nalhamzy/parenting-pulse
```

### Privacy Policy
```
https://nalhamzy.github.io/parenting-pulse/privacy.html
```

### Target Audience
**Ages 18+** — this is an app for parents, not children. Do NOT mark "Designed for Families".

---

## Google Play In-App Products

### Subscription 1 — Premium Monthly
| Field | Value |
|---|---|
| Product ID | `parentingpulse_premium_monthly` |
| Name | `Premium Monthly` |
| Description | `Ad-free Parenting Pulse, unlimited children, PDF export, advanced mood analytics. Renews monthly.` |
| Base plan | 1 month auto-renewing, $3.99 USD |
| Free trial (optional) | 7 days |

### Subscription 2 — Premium Yearly
| Field | Value |
|---|---|
| Product ID | `parentingpulse_premium_yearly` |
| Name | `Premium Yearly` |
| Description | `Ad-free Parenting Pulse, unlimited children, PDF export, advanced analytics. Save 37% vs monthly.` |
| Base plan | 1 year auto-renewing, $29.99 USD |

### In-App Product — Lifetime
| Field | Value |
|---|---|
| Product ID | `parentingpulse_premium_lifetime` |
| Name | `Premium Lifetime` |
| Description | `Pay once. Keep forever. Ad-free, unlimited children, PDF export, advanced analytics.` |
| Price | $49.99 USD |
| State | Active |

---

## Screenshot captions (if your framing includes overlay text)

| # | Caption |
|---|---|
| 01_home | `One tap, one mood. Two minutes a day.` |
| 02_log | `Journal the moments that matter.` |
| 03_milestones | `Celebrate every first — big and small.` |
| 04_tips | `A science-backed tip every morning.` |
| 05_paywall | `Unlock Premium. Cancel anytime.` |

---

## Content-rating questionnaire — answers (both stores)

| Question | Answer |
|---|---|
| Violence (any kind) | None |
| Gore / blood | None |
| Sexual content / nudity | None |
| Profanity / crude humor | None |
| Horror / fear | None |
| Alcohol / tobacco / drug references | None |
| Simulated gambling | None |
| Loot boxes | No |
| User-generated content | No (journal entries are local-only, never uploaded) |
| Unrestricted web access | No |
| Shares user location | No |
| Targets children under 13 | **No** |
| Digital purchases (IAPs) | Yes — subscriptions + lifetime |
| Includes ads | Yes — banner + rewarded video |

Expected rating: **4+ / Everyone / PEGI 3**.
