# Tech Stack

## Backend
- Supabase Edge Functions (Deno runtime)
- Supabase PostgreSQL database with Row Level Security (RLS)
- TypeScript for edge functions
- Deno standard library imports via URL (`https://deno.land/std@0.168.0/`)
- Supabase JS client via ESM (`https://esm.sh/@supabase/supabase-js@2`)

## Frontend
- Static HTML/CSS/JS (no framework, no build step)
- Vanilla JavaScript with ES modules (`export function`)
- Deployed to GitHub Pages via GitHub Actions
- Config injected at deploy time via `sed` replacement in CI

## Database
- PostgreSQL via Supabase
- Migrations in `supabase/migrations/` (raw SQL files, numbered sequentially)
- Supabase CLI for `db push` and `functions deploy`

## Testing
- Vitest (v1.6+) as test runner
- fast-check (v3.19+) for property-based testing
- Tests run in Node environment (not Deno), so edge function logic is inlined/duplicated in test files
- Test files: `supabase/tests/*.test.ts`

## Third-Party Integrations
- Feishu Open API (飞书开放平台) for Bitable record sync, with retry logic (3 attempts, exponential backoff)
- WeCom (企业微信) webhook for markdown notifications

## CI/CD
- GitHub Actions workflow at `.github/workflows/deploy.yml`
- Frontend auto-deploys to GitHub Pages on push to `main` (path-filtered to `Front/`)
- Supabase functions deployed manually via `supabase functions deploy submit-assessment`

## Common Commands

```bash
# Run tests (single run, no watch)
cd supabase && npm test

# Deploy edge function
supabase functions deploy submit-assessment

# Push database migrations
supabase db push

# Set secrets for edge functions
supabase secrets set KEY=value
```

## Environment Variables
See `.env.example` for the full list. Secrets are managed via `supabase secrets set` for edge functions and GitHub Actions secrets for frontend config injection.
