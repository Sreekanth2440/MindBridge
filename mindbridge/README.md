# MindBridge

Cross-platform student mental health and emotional wellness companion built with **Flutter (Dart)**.

> **Note:** MindBridge supports everyday emotional wellness and is not a substitute for professional healthcare, therapy, or emergency services.

## Features

- **Welcome, Auth & 3-Step Onboarding** — Sign up, log in (demo account available), and personalize focus, goals, check-in time, and AI support tone.
- **5-Tab Navigation Shell** — `Home`, `Mood`, `AI Companion`, `Insights`, and `Profile` preserved via `IndexedStack`.
- **Mood Tracking & Daily Journal** — 5 mood presets (*Serene*, *Hopeful*, *Reflective*, *Heavy*, *Restless*), 1–10 intensity slider, context tags, journaling, and keyword sentiment/risk screening.
- **AI Emotional Support Companion** — Starter prompts, style-adaptive replies, typing indicator, and crisis-keyword helpline cards.
- **Guided Breathing** — Animated *Box Calm*, *4-7-8 Relax*, and *Gentle Balance* sessions with 1, 3, or 5-minute timers.
- **Insights & Analytics** — Weekly/monthly mood trends, streaks, distribution bars, and monthly mood calendar.
- **Stress & Wellness Check-In** — 6-question assessment (`0–18`) with tiered feedback and recommendations.
- **Consultant Directory** — Search and filter Kerala mental health professionals by category, all 14 districts, and 5 languages, with bookmarks.
- **Support & Helplines** — One-tap copy for Tele-MANAS (`14416`), Kiran (`1800-599-0019`), Emergency (`112`), and `988`, plus 5-4-3-2-1 grounding.

## Project Layout

```text
lib/
├── core/
│   ├── theme/       # AppColors & Material 3 AppTheme
│   ├── utils/       # Form validators
│   └── widgets/     # Shared buttons, inputs, logo, chips
├── features/
│   ├── assessment/
│   ├── auth/
│   ├── breathing/
│   ├── companion/
│   ├── consultants/
│   ├── home/
│   ├── insights/
│   ├── mood/
│   ├── navigation/
│   ├── profile/
│   ├── support/
│   └── welcome/
└── main.dart
```

## Tech Stack

- **Frontend:** Flutter SDK, Dart `^3.14.2`, `material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8`
- **Testing & Linting:** `flutter_test`, `flutter_lints: ^6.0.0`
- **Current Data Layer:** In-memory mock services (`Mock*Service`) and `ConsultantRepository` (session-only; resets on full app restart)
- **Planned Backend:** Django REST Framework, Python NLP, Django Admin, PostgreSQL / MySQL

## Running Locally

```bash
flutter pub get
flutter run
```

## Verification

```bash
flutter analyze
flutter test
```

## Demo Account

- **Email:** `demo@mindbridge.app`
- **Password:** `MindBridge123`

## Documentation

See [SRS_Document.md](SRS_Document.md) for the complete Software Requirements Specification.
