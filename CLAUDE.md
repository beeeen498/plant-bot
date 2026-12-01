# Plant Bot

AI garden helper for my home garden. See README.md for the overview and TODO.md for the roadmap and current focus.

## Structure

- `apps/web`: Next.js (website pages + API routes), deployed on Vercel
- `packages/shared`: shared types and Zod schemas (`@plant-bot/shared`)
- `supabase/`: migrations (`migrations/`), pgTAP database tests (`tests/`), local config
- `services/ai`: Python AI service (Phase 7, not managed by pnpm)
- `docs/`: DEVLOG, DEBUG, decisions (ADRs), notes

## Commands (run from the root)

- `pnpm install`: install everything
- `pnpm --filter @plant-bot/web dev`: run the website locally
- `pnpm lint` / `pnpm typecheck`: checks before a pull request (CI runs the same)
- `supabase start`: run the local Supabase (needs Docker Desktop)
- `supabase migration new <name>`: create a migration
- `supabase db reset`: rebuild the local database from the migrations (wipes local data)
- `supabase test db`: run the database tests
- `supabase db push --remote --dry-run`, then `supabase db push --remote`: apply migrations to production (ask first). CLI v3 targets local by default; `--remote` = the linked project

## Conventions

- One lockfile at the root; pnpm settings only in the root `pnpm-workspace.yaml`
- Package names scoped with `@plant-bot/`
- Feature folders; adapters for outside services (weather, AI)
- Conventional Commits: `feat:`, `fix:`, `chore:`, `docs:`
- Branches + pull requests from Phase 1 on
- Never commit secrets; new env var names also go in `apps/web/.env.example`
- Every table has `user_id` and Row Level Security, with a pgTAP test that proves it
- Never edit a migration that has already run; write a new one

## Next.js

This is Next.js 16. Follow @apps/web/AGENTS.md before writing Next.js code.
