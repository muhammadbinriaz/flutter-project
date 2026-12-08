# Leads MVP

A presentation-first Flutter web app for demonstrating a lead-generation UI.
This version intentionally uses mock data only. There is no database, scraper,
AI service, or live API in the demo.

## Run

```powershell
flutter pub get
flutter run -d web-server --web-hostname localhost --web-port 3000
```

Demo login:

```text
Email: alex@leads.mvp
Password: leads123
```

## Simple project structure

```text
lib/
  main.dart       App entry point and login/dashboard switch
  theme.dart      Global colors and Material theme
  models.dart     Lead and status data types
  mock_data.dart  Six demo leads and mock lead generation
  auth.dart       Mock login screen and validation
  dashboard.dart  Dashboard, lead list, insights, profile, and actions
```

## Demo flow

1. Sign in with the demo credentials.
2. Review the dashboard and six prepared mock leads.
3. Open Leads and filter by status.
4. Tap a lead to view details.
5. Open Profile and use **Add mock leads**.
6. Enter company names and show the new rows appearing in the lead sheet.
7. Export the mock lead sheet as CSV.
8. Use **Log out** to return to login.

## Verify

```powershell
flutter analyze
flutter test
flutter build web
```
