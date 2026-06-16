# WorkReport AI

**AI Daily Field Report + Manager Dashboard** for Indian SMEs, sales teams, field staff, service engineers, agencies, distributors, and small businesses.

## Features

- **Voice & Text Reports** — Speak or type in Hindi, Gujarati, or English
- **AI Report Generation** — Converts casual input into professional daily reports
- **Manager Dashboard** — Sales, visits, expenses, team ranking, charts
- **Attendance** — Check-in/check-out with location capture
- **PDF Export** — Beautiful daily, weekly, monthly reports
- **WhatsApp Share** — Share reports instantly
- **Multilingual UI** — Hindi, English, Gujarati
- **Subscription Plans** — Free, Starter (₹99), Business (₹299), Pro (₹999)

## Tech Stack

- Flutter 3.x / Dart 3.x
- Clean Architecture + Repository Pattern
- Riverpod (state management)
- Firebase (Auth, Firestore, Storage, FCM)
- Hive (local cache)
- OpenAI-compatible AI API
- PDF generation, Speech-to-text

## Project Structure

```
lib/
├── core/           # Constants, theme, errors, utils, router, localization
├── domain/         # Entities, repository interfaces
├── data/           # Models, datasources, repository implementations
├── services/       # AI, PDF, speech, notifications
├── presentation/   # Providers, screens, widgets
└── main.dart
```

## Setup

### 1. Install dependencies

```bash
cd workreport_ai
flutter pub get
```

### 2. Configure Firebase

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Deploy Firestore rules:

```bash
firebase deploy --only firestore:rules
```

### 3. Configure AI API (optional)

The app includes a **local rule-based fallback** when no API key is set.

For OpenAI or compatible API:

```bash
flutter run --dart-define=AI_API_KEY=your_api_key
```

Optional defines:
- `AI_BASE_URL` — API base URL (default: OpenAI)
- `AI_MODEL` — Model name (default: gpt-4o-mini)

### 4. Run the app

```bash
flutter run
```

## User Flows

**Manager:** Login → Create Company → Add Employees → Dashboard → View Reports → Export PDF

**Employee:** Login → Join Company → Check-in → Voice/Type Report → AI Preview → Submit → Share

## Subscription Plans

| Plan     | Price      | Employees  |
|----------|------------|------------|
| Free     | ₹0         | 1          |
| Starter  | ₹99/month  | 5          |
| Business | ₹299/month | 20         |
| Pro      | ₹999/month | Unlimited  |

## Security

- Role-based Firestore security rules
- Employees can only read their own reports
- Managers can read company-wide data
- Location permission only for attendance
- API keys via `--dart-define` (not in source code)

## Play Store

1. Update `firebase_options.dart` with production Firebase config
2. Set up signing in `android/app/build.gradle`
3. Add privacy policy URL
4. Configure in-app billing for subscriptions (Razorpay/Play Billing)
5. `flutter build appbundle --release --dart-define=AI_API_KEY=xxx`

## License

Proprietary — WorkReport AI
