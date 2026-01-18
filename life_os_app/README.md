# Life OS - Gen-Z Personal Operating System

A premium, production-ready Flutter app for tracking habits, tasks, workouts, business KPIs, journal entries, and mood - all in one beautiful, dark-first interface.

## Features

### Habits Module
- Monthly grid view with tap-to-toggle completion
- Heatmap intensity visualization
- Streak tracking with celebration animations
- Multiple schedule types (daily, specific days, interval)

### Tasks Module
- Kanban-style lanes: Now, Next, Later, Done
- Drag-and-drop reordering
- Priority levels with visual indicators
- Effort estimation chips

### Gym Module
- Workout templates with exercise library
- Active session logging with rest timer
- Progress tracking and personal records
- Weekly/monthly stats

### Business Module
- Weekly KPI tracking dashboard
- Sales pipeline with lead stages
- Revenue charts and trends
- Goal setting and progress

### Journal & Mood
- Daily mood check-in (15-second flow)
- Gratitude journaling
- Mood-habit correlation insights
- Beautiful entry cards

### Analytics
- Completion rate charts
- Mood trend visualization
- Category breakdown
- AI-powered insights

### Premium Features
- Subscription management via RevenueCat
- Feature gating with entitlements
- Beautiful paywall UI
- 7-day free trial

## Tech Stack

- **Framework**: Flutter 3.x / Dart
- **State Management**: Riverpod
- **Navigation**: go_router
- **Backend**: Firebase (Auth, Firestore, Functions, Messaging, Analytics, Crashlytics)
- **Subscriptions**: RevenueCat
- **Models**: Freezed + json_serializable
- **Charts**: fl_chart
- **Animations**: flutter_animate
- **Icons**: Iconsax

## Project Structure

```
lib/
├── core/
│   ├── theme/           # Design system (colors, typography, spacing)
│   ├── widgets/         # Reusable custom widgets
│   ├── router/          # Navigation configuration
│   ├── services/        # App services (haptics, etc.)
│   └── animations/      # Custom page transitions
├── features/
│   ├── auth/            # Authentication screens
│   ├── onboarding/      # Onboarding flow
│   ├── dashboard/       # Main dashboard
│   ├── habits/          # Habits module
│   ├── tasks/           # Tasks module
│   ├── gym/             # Workout module
│   ├── business/        # Business KPIs
│   ├── journal/         # Journal entries
│   ├── mood/            # Mood check-in
│   ├── analytics/       # Analytics dashboard
│   ├── settings/        # App settings
│   └── subscription/    # Paywall
├── shared/
│   ├── domain/models/   # Data models (Freezed)
│   └── data/repositories/ # Data repositories
├── app.dart
├── main.dart
└── firebase_options.dart

functions/
├── src/
│   └── index.ts         # Cloud Functions
├── package.json
└── tsconfig.json
```

## Setup

### Prerequisites

- Flutter 3.16+ installed
- Firebase CLI installed
- Node.js 18+ for Cloud Functions

### Installation

1. Clone the repository:
```bash
git clone <repo-url>
cd life_os_app
```

2. Install Flutter dependencies:
```bash
flutter pub get
```

3. Configure Firebase:
```bash
flutterfire configure
```

4. Set up Cloud Functions:
```bash
cd functions
npm install
cd ..
```

5. Run the app:
```bash
flutter run
```

### Firebase Setup

1. Create a new Firebase project at [console.firebase.google.com](https://console.firebase.google.com)

2. Enable the following services:
   - Authentication (Email, Google, Apple)
   - Cloud Firestore
   - Cloud Functions
   - Cloud Messaging
   - Analytics
   - Crashlytics
   - Remote Config

3. Deploy Firestore rules:
```bash
firebase deploy --only firestore:rules
```

4. Deploy indexes:
```bash
firebase deploy --only firestore:indexes
```

5. Deploy Cloud Functions:
```bash
firebase deploy --only functions
```

### RevenueCat Setup

1. Create an account at [revenuecat.com](https://www.revenuecat.com)
2. Add your app (iOS and Android)
3. Configure products in App Store Connect / Google Play Console
4. Add API keys to the app

## Design System

### Colors
- Primary: `#8B5CF6` (Purple)
- Secondary: `#EC4899` (Pink)
- Background: `#0A0A0F` (Dark)
- Surface: `#141420`

### Typography
- Font: Inter (Google Fonts)
- Display: 32px bold
- Heading: 24px semibold
- Body: 16px regular
- Label: 14px medium

### Spacing Scale
- `xs`: 4px
- `sm`: 8px
- `md`: 16px
- `lg`: 24px
- `xl`: 32px

## Free Tier Limits

- 5 habits
- 30 tasks per month
- 1 workout template
- Basic analytics
- No business module

## Pro Features

- Unlimited habits
- Unlimited tasks
- Unlimited templates
- Advanced analytics
- Business module
- AI insights
- Cloud backup
- Priority support

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License - see LICENSE file for details.

---

Built with ❤️ using Flutter
