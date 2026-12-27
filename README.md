# Expense Tracker

A Flutter expense-tracking application with Supabase integration.

## Portfolio highlights

- Authentication workflows using Supabase.
- Transaction creation, editing, deletion and user-filtered queries.
- Dashboard, budgeting and chart screens.
- Flutter source organized into separate screens; light/dark theme handling.

## Screenshots

Actual Flutter widget renders from the proposed hardening branch (390 × 844 logical pixels), captured during the passing [GitHub Actions run](https://github.com/mohamed-faez-barakat/Expense-Tracker-Flutter/actions/runs/52124606353). No real account or personal data is shown.

| Welcome | Login | Sign up |
| --- | --- | --- |
| <img src="screenshots/expense-welcome.png" width="220" alt="Welcome screen"> | <img src="screenshots/expense-login.png" width="220" alt="Login screen"> | <img src="screenshots/expense-signup.png" width="220" alt="Signup screen"> |

## Source map

| Area | Source |
| --- | --- |
| App initialization | [main.dart](lib/main.dart) |
| Authentication | [Login.dart](lib/Login.dart), [Signup.dart](lib/Signup.dart) |
| Dashboard | [Home.dart](lib/Home.dart) |
| Transactions | [transaction.dart](lib/transaction.dart), [add_transaction.dart](lib/add_transaction.dart) |
| Budgets and charts | [budget.dart](lib/budget.dart), [chart.dart](lib/chart.dart) |

## Database access checklist

The source filters transaction requests by the signed-in user's ID. Client-side filtering alone does not enforce authorization. Review the separate [Row Level Security example](docs/rls-example.sql) in a disposable Supabase project, and verify that two distinct test accounts cannot select, insert, update or delete each other's records. Existing policies must be audited before any deployment.

## Current project structure

The Flutter source is under `lib/`. The codebase includes screens and flows for:

- Welcome, sign-up, login, email verification, and password reset
- Home dashboard and transaction management
- Adding transactions
- Budgets, charts, and currency-related screens
- Light and dark theme handling

The app uses Supabase authentication and queries transaction data from a Supabase table.

## Tech stack

- Flutter / Dart
- Supabase Flutter
- fl_chart
- HTTP

## Requirements

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`
- Android Studio or Visual Studio Code with Flutter and Dart extensions
- A Supabase project configured for the app's authentication and database schema

## Run locally

1. Clone the repository.
2. Open a terminal in the repository root.
3. Install packages:

   ```bash
   flutter pub get
   ```

4. Configure the Supabase project URL and publishable key in `lib/main.dart` for your own environment. Do not put a Supabase service-role key or other server secret in a client application.
5. Confirm that the Supabase database has the table and columns expected by the app.
6. Run the application:

   ```bash
   flutter run
   ```

## Security notes

The Supabase publishable key is intended for client-side use, but database access must be protected with correctly configured Row Level Security (RLS) policies. Never expose a service-role key. Review the Supabase policies before using real user data.

## Repository notes

Generated Flutter build output and local tool caches should not be committed. The existing `.gitignore` excludes the main generated directories.

## Owner isolation migration

The migration in `supabase/migrations/202612270001_owner_isolation.sql` applies restrictive owner checks to transactions and budgets. Apply only in a disposable staging project after reviewing existing schema, grants and policies; it has not been deployed to or tested against a live Supabase instance. Create two fictional users with at least one transaction and budget each, then execute `psql -v user_a=UUID -v user_b=UUID -f supabase/tests/owner-isolation.sql` as an administrator in staging to verify cross-user reads, updates, deletes and reassignment. Repeat with the IDs reversed. Do not use real records or production credentials.
