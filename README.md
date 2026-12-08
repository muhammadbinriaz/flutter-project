# Leads MVP

A Flutter web lead-research workspace backed by Supabase. Users create a
campaign, add business leads with a source URL, track their pipeline, and
request a Groq-generated company summary, fit score, and outreach draft. AI
results are suggestions for human review; the app does not send outreach or
scrape websites.

## Supabase setup

1. Create a Supabase project and enable **Authentication → Providers → Email**.
   If email confirmation is on, configure the project Site URL and redirect URL
   for your local or deployed web app.
2. In **SQL Editor**, run
   [`supabase/migrations/20261208210000_initial_schema.sql`](supabase/migrations/20261208210000_initial_schema.sql).
   It creates the campaign, lead, and activity tables, plus owner-scoped Row
   Level Security policies.
3. Copy the project URL and the browser-safe **publishable** key from the
   project's API settings. Do not use the `service_role` key in Flutter.
4. Configure the `GROQ_API_KEY` and `GROQ_MODEL` Edge Function secrets in
   **Project Settings → Edge Functions → Secrets**. Select a model currently
   available to your Groq account. Never put the Groq key in the Flutter app,
   source control, or chat.
5. From the repository root, deploy the function with the Supabase CLI:

   ```powershell
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   supabase functions deploy analyze-lead
   ```

   Supabase supplies the function's project URL and anon key automatically.
   The function validates the signed-in user and uses Row Level Security when
   reading and updating their lead.

## Run locally

Pass the Supabase URL and publishable key at build/run time:

```powershell
flutter pub get
flutter run -d chrome `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```

For static web hosting, build with the same defines and publish `build/web`:

```powershell
flutter build web `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```

When the defines are missing, the app displays a setup prompt rather than
falling back to mock authentication or data.

## Demo workflow

1. Create an account with your full name and sign in. Existing users can change
   their display name from **Profile → Update display name**.
2. Open **Profile → Campaign settings** and enter the offer and ideal customer
   profile.
3. Add a company and enter its business details plus the public URL where the
   details were verified.
4. Open the lead and choose **Analyze with AI**.
5. Review the saved summary, fit rationale, and outreach draft; update the lead
   status when appropriate.
6. Export the campaign's leads as CSV.

## Verify

```powershell
flutter analyze
flutter test
flutter build web
```
