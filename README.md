# freelance-finder-ai

A Flutter + Supabase app for finding, evaluating, and contacting freelancers with AI-assisted workflows.

You describe what you need built. The app runs a Supabase Edge Function that searches/scrapes profiles, scores matches, and then lets you generate project briefs, outreach messages, interview questions, negotiation scripts, and contracts for any candidate.

---

### How it works

1. **Client (`lib/`)**: A Flutter app (using `provider` + `go_router`) with a landing page, auth flow, search wizard, candidate cards, bookmarks, and search history.
2. **Backend (`supabase/`)**: Postgres schema migrations plus 7 Deno/TypeScript Edge Functions (`find-freelancers`, `refresh-profile`, `generate-brief`, `generate-outreach`, `generate-interview`, `generate-negotiation`, `generate-contract`) that call external LLM/scraping APIs and persist results in Supabase.

---

### Codebase layout

```text
lib/
  main.dart                 # Supabase init + app entry point
  app_constants.dart        # Env-configured Supabase URL, anon key, project ID
  router.dart               # GoRouter routes + auth guards
  pages/                    # landing_page, auth_page, home_page, dashboard_page
  providers/                # auth_provider, currency_provider, theme_provider
  services/                 # supabase_service, edge_function_service
  widgets/                  # search_wizard, freelancer_card, bookmarks_tab, etc.
supabase/
  migrations/               # SQL schema (initial_schema, add_ai_brief)
  functions/                # 7 Edge Functions for search & AI generation
```

---

### Packages

* **Container Package (GitHub Packages):** The Flutter Web build is packaged as an `nginx:alpine` Docker image and published to GitHub Container Registry (`ghcr.io/harshvishwakarma0/freelance-finder-ai:latest`).
  ```bash
  docker pull ghcr.io/harshvishwakarma0/freelance-finder-ai:latest
  docker run -p 8080:80 ghcr.io/harshvishwakarma0/freelance-finder-ai:latest
  ```
* **Flutter Dependencies (`pubspec.yaml`):** `supabase_flutter`, `go_router`, `provider`, `http`, `shared_preferences`, `cached_network_image`, `url_launcher`, `google_fonts`, `intl`, `uuid`.

---

### Releases

Pre-built Android APKs (`app-release.apk`) are published in the **GitHub Releases** tab via `.github/workflows/release.yml`, which runs `flutter analyze`, builds the release APK and Web bundle, and tags `v1.0.0`.

*(Since the release APK uses placeholder Supabase defaults for security, build from source with `--dart-define` when connecting to your own Supabase project.)*

---

### Run locally

1. **Set up Supabase**
   Apply the migrations in `supabase/migrations/` and deploy the functions in `supabase/functions/` with your API keys configured in Supabase secrets (`SUPABASE_SERVICE_ROLE_KEY`, OpenRouter/Firecrawl keys as used by the functions).

2. **Install Flutter dependencies & run**
   ```bash
   flutter pub get
   flutter run \
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY \
     --dart-define=SUPABASE_PROJECT_ID=YOUR_PROJECT_ID
   ```
