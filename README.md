# SmartBudget

Budget management app built with Flutter and Firebase (web and Android).

Live demo: https://smart-budget-714b0.web.app

## Features

- Email/password authentication (sign up, sign in, password reset, sign out)
- Income and expense tracking, edit and delete
- Monthly budget per category with alerts (warning from 80 %, exceeded above 100 %)
- Monthly dashboard: balance, income, expenses, recent transactions
- Transaction search and filters (text, type, category), swipe-to-delete with undo
- CSV export of the filtered month (copied to the clipboard)
- Statistics: spending breakdown by category, change vs previous month, 6-month trend
- Savings goals: create, contribute, withdraw, delete
- Per-user data in Firestore, protected by security rules

## Architecture

```
screens/widgets -> providers (state) -> services/repositories -> Firebase
```

| Folder | Role |
|---|---|
| `lib/main.dart` | Entry point, Firebase init, provider setup |
| `lib/models/` | Domain models and `AuthFailure` |
| `lib/services/` | `AuthService` (Firebase Auth), `BudgetRepository` (Firestore + in-memory) |
| `lib/providers/` | `AuthProvider`, `BudgetProvider` |
| `lib/screens/` | Auth pages, `AuthGate`, home tabs, transaction form |
| `lib/utils/` | Theme, validators, formatters |
| `lib/widgets/` | Reusable components |

Startup flow: `main` -> Firebase init -> `SmartBudgetApp` -> `AuthGate` -> `LoginPage` or `HomePage`.

Firestore layout: `users/{uid}/transactions/{id}` and `users/{uid}/budgets/{category}` and `users/{uid}/goals/{id}`.
Rules: `firestore.rules` (a user can only access `users/{their uid}/**`).

## Getting started

```
flutter pub get
flutter run -d chrome
```

Firebase project: `smart-budget-714b0`. To regenerate the configuration:

```
flutterfire configure --project=smart-budget-714b0
```

Note: `firebase_options.dart` and `google-services.json` hold public client
identifiers, not secrets. Access is enforced by the Firestore rules.

## Checks

```
flutter analyze
flutter test
```

`integration_test/app_test.dart` is an end-to-end test meant to run against the
Firebase emulators (`firebase emulators:start --only auth,firestore`). It has not
been run yet.

## Known limitations

- Amounts are stored as floating-point numbers.
- Currency (DT), categories and the 80 % threshold are hard-coded.
- French only; no dark mode or RTL layout.
