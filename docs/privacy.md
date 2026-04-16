---
title: Privacy Policy
permalink: /privacy.html
---

# Parenting Pulse — Privacy Policy

_Effective date: 17 April 2026_

Parenting Pulse ("the app") is built by Nasir Alhamzy. This policy explains what the app does — and more importantly, what it does NOT — with your information.

## TL;DR

- **No account. No login.** The app works in full on first launch, no signup.
- **No third-party analytics.** No Google Analytics, no Facebook SDK, no Mixpanel, no Sentry, nothing.
- **No advertising networks.** No AdMob, no Meta Audience Network, no ad brokers — Parenting Pulse is ad-free by design, on every tier.
- **No data brokers. No data sales. Ever.**
- All of your family data — children, logs, moods, milestones, tips you've read — is stored **on your device only**.
- In-app purchases are handled entirely by Apple App Store / Google Play. Parenting Pulse never sees your card.

## What we collect

**Nothing.** There is no analytics pipeline, no crash reporter, no usage telemetry.

The only data that touches Apple or Google servers is the App Store / Play Store purchase transaction itself, which is handled by their platforms — not by us. We receive a purchase confirmation token and use it only to unlock premium features on your device.

## What stays on your device

All of the following lives only in your phone's encrypted app sandbox:

- Child profiles (name, birthdate, emoji, color)
- Log entries (mood, sleep, meals, screen time, activities, notes)
- Milestones (both the CDC-seeded catalog and any custom milestones you add)
- Daily tip rotation index
- Your premium status

Uninstalling the app deletes all of it. We cannot recover it for you — because we never had it.

## Optional cloud backup (Pulse+ premium only)

If and when you opt into encrypted cloud backup (future Pulse+ feature), your data is encrypted **on your device** with a key derived from a password you choose. We store only the ciphertext. We cannot read it, and neither can anyone at our cloud provider. When you turn backup off, the ciphertext is deleted.

Until you explicitly enable this feature and choose a password, **no data leaves your device**.

## In-App Purchases

- Processed by Apple App Store (iOS) or Google Play Billing (Android).
- Apple / Google receive standard purchase metadata (account, price, timestamp). We do not.
- Parenting Pulse receives a signed receipt containing only the product ID and purchase state. We use this to flip a `premiumState.activeProductId` flag in local storage.

## Children's data & COPPA

Parenting Pulse is designed to be used **by caregivers** (parents, grandparents, nannies), not by children. The content you log is about your child, not authored by them. We do not knowingly collect personal information from children under 13. Because the app ships zero-collection by default, we are not subject to COPPA's data-collection provisions.

## GDPR / California / Australia

- **Right to access**: everything is already on your device — view the journal to see all of it.
- **Right to deletion**: uninstall the app; all local data is erased.
- **Right to portability**: PDF export (Pulse+) produces a human-readable export of your full journal.
- **Right to object**: there is no processing to object to.

## Permissions we request

- iOS / Android: **no runtime permissions by default**. The app does not request camera, microphone, photos, contacts, calendar, or location.
- Future features (e.g. milestone photo attachments) will request Photos permission at the point you tap "Add photo" — never at launch.

## Ads

Parenting Pulse does not show ads. Not on the free tier, not anywhere. Premium is the only revenue path — that's the point.

## Changes to this policy

If we change anything material, we'll bump the Effective Date at the top and surface an in-app notice before the change takes effect.

## Contact

Privacy questions? Email **nalhamzy@gmail.com**. We answer every message.
