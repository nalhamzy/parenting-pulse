# Parenting Pulse

A warm, science-backed companion for quality parenting. Log moods, track
firsts, and get one bite-sized, research-informed tip every morning —
all local-first, no account, no cloud.

## Why this exists

The App Store is full of heavy "baby tracker" apps bolted onto a medical
chassis, or fluffy affirmation apps with no structure. Parenting Pulse
sits in the gap: light enough to open in 2 seconds, deep enough to reveal
patterns across weeks — with a tone that reads as a friend, not a form.

## What's in the MVP

- **Multiple children.** Switch between kids with one tap.
- **Quick logs.** Mood, sleep, meals, screen time, activities, and
  "connection wins" — each a 2-tap entry.
- **Daily tip.** A different, research-informed piece of guidance every
  morning, pulled from a curated catalog spanning connection, emotion
  coaching, limits, play, and more.
- **Milestone map.** A CDC-inspired catalog (2 months → 5 years)
  auto-seeded per child, with the option to add custom firsts.
- **Trends.** 7-day mood average, log streak, today's snapshot.

## Run

```bash
flutter pub get
flutter run
```

## Architecture (Color Chaos pipeline pattern)

- `core/constants/theme.dart` — warm pastel palette + gradients.
- `core/models/` — `ChildProfile`, `LogEntry`, `Milestone` (Equatable + JSON).
- `core/services/storage_service.dart` — local JSON over SharedPreferences.
- `core/data/` — curated tips + milestone catalog.
- `providers/` — Riverpod notifiers for children, entries, milestones,
  navigation, and a single overridable `storageServiceProvider`.
- `screens/` — dashboard, log journal, milestones, tips, settings,
  + two bottom sheets (child editor, quick log).
- `widgets/common/` — `GradientButton`, `SoftCard`, `ChildAvatar`.

## Tests

```bash
flutter test
```
