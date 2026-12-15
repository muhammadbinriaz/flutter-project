# Leads MVP

A Flutter web lead-research workspace backed by Supabase. Users create a
campaign, look up a US-listed company by website in a curated, source-linked
catalog, and request a Groq-generated campaign-fit analysis and outreach draft.
If a company is not in the catalog, Groq can return a best-effort profile from
model knowledge; the app labels this data unverified and not live web research.
The app does not scrape websites or send outreach.

The starter catalog contains 30 US-listed companies. Its ranking data follows
the 2025 Fortune 500 list (mostly fiscal year 2024); each profile includes
company and SEC filing references. These are historical snapshots, not live
company research.

## Supabase setup

1. Create a Supabase project and enable **Authentication → Providers → Email**.
   If email confirmation is on, configure the project Site URL and redirect URL
   for your local or deployed web app.
2. In **SQL Editor**, run
   [`supabase/migrations/20261208210000_initial_schema.sql`](supabase/migrations/20261208210000_initial_schema.sql).
   It creates the campaign, lead, and activity tables, plus owner-scoped Row
   Level Security policies.
3. Run
   [`supabase/migrations/20261209000000_company_research_catalog.sql`](supabase/migrations/20261209000000_company_research_catalog.sql)
   after the initial schema migration. It adds company research fields and the
   read-only company catalog.
4. Copy the project URL and the browser-safe **publishable** key from the
   project's API settings. Do not use the `service_role` key in Flutter.
5. Configure the `GROQ_API_KEY` and `GROQ_MODEL` Edge Function secrets in
   **Project Settings → Edge Functions → Secrets**. Select a model currently
   available to your Groq account. Never put the Groq key in the Flutter app,
   source control, or chat.
6. From the repository root, deploy both functions with the Supabase CLI:

   ```powershell
   npx supabase login
   npx supabase link --project-ref YOUR_PROJECT_REF
   npx supabase functions deploy analyze-lead
   npx supabase functions deploy research-company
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
3. In **Leads → Research company website**, enter a supported company domain
   such as `amazon.com`. Review the profile, its reporting date, and source
   links before adding it.
4. For a domain outside the catalog, review the Groq-generated profile. It is
   explicitly marked unverified and is based on model knowledge, not a live
   website search.
5. If campaign details are configured, the app requests a Groq fit analysis.
   Review its rationale and outreach draft, then update the lead status.
6. Export the campaign leads, profile fields, provenance, and AI analysis as
   CSV (which can be opened in Excel).

### Seeded company catalog

These 30 domains are included in the catalog migration. `google.com`,
`facebook.com`, `fb.com`, `comcastcorporation.com`, and `disney.com` are
alternate domains for the matching company.

| Company | Domain |
| --- | --- |
| Walmart Inc. | `walmart.com` |
| Amazon.com, Inc. | `amazon.com` |
| Apple Inc. | `apple.com` |
| Berkshire Hathaway Inc. | `berkshirehathaway.com` |
| Alphabet Inc. | `abc.xyz` |
| Exxon Mobil Corporation | `exxonmobil.com` |
| JPMorgan Chase & Co. | `jpmorganchase.com` |
| Costco Wholesale Corporation | `costco.com` |
| Microsoft Corporation | `microsoft.com` |
| Chevron Corporation | `chevron.com` |
| Bank of America Corporation | `bankofamerica.com` |
| General Motors Company | `gm.com` |
| Ford Motor Company | `ford.com` |
| Meta Platforms, Inc. | `meta.com` |
| The Home Depot, Inc. | `homedepot.com` |
| Verizon Communications Inc. | `verizon.com` |
| NVIDIA Corporation | `nvidia.com` |
| The Goldman Sachs Group, Inc. | `goldmansachs.com` |
| Wells Fargo & Company | `wellsfargo.com` |
| Comcast Corporation | `comcast.com` |
| AT&T Inc. | `att.com` |
| Morgan Stanley | `morganstanley.com` |
| Target Corporation | `target.com` |
| Tesla, Inc. | `tesla.com` |
| Dell Technologies Inc. | `dell.com` |
| PepsiCo, Inc. | `pepsico.com` |
| The Walt Disney Company | `thewaltdisneycompany.com` |
| United Parcel Service, Inc. | `ups.com` |
| Johnson & Johnson | `jnj.com` |
| FedEx Corporation | `fedex.com` |

### Viva walkthrough

1. Set the campaign offer and ideal customer profile in **Profile → Campaign
   settings**.
2. In **Leads → Research company website**, choose the `amazon.com` example.
   Explain that this returns a stored, source-linked catalog snapshot rather
   than scraping the live website.
3. Review its reporting period and source links, add it to leads, then show the
   AI fit score and outreach draft. The draft is for human review; the app does
   not send outreach.
4. If the `research-company` function and Groq secret are configured, try a
   non-catalog domain such as `notion.so` to show the separate, unverified AI
   estimate path. It is based on model knowledge, not live web research.
5. Optionally export the resulting lead sheet as CSV.

## Verify

```powershell
flutter analyze
flutter test
flutter build web
```
