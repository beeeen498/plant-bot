# Plant Bot

Plant Bot is an AI garden helper I'm building for my home garden. It tracks my plants and their care history, combines weather data with care rules to plan daily tasks, and uses AI to explain what to do and why.

🚧 Work in progress - currently in early setup.

Live: https://plant-bot-iota.vercel.app

## Stack

- Next.js (website + API) in `apps/web`
- Supabase (database, login, storage)
- pnpm workspaces monorepo

## Run locally

1. `git clone https://github.com/beeeen498/plant-bot.git && cd plant-bot`
2. `pnpm install`
3. `cp apps/web/.env.example apps/web/.env.local`, then fill in your Supabase URL and publishable key
4. `pnpm --filter @plant-bot/web dev`

## Database

The database structure lives in Git as migrations in `supabase/migrations/`, run in order by their timestamp. You need the [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started) and Docker Desktop (running).

- Start / stop the local Supabase: `supabase start` / `supabase stop` (Studio: http://127.0.0.1:54323)
- Create a migration: `supabase migration new <name>`, then write the SQL in the new file
- Apply all migrations locally: `supabase db reset` (wipes the local data and rebuilds it)
- Run the database tests (`supabase/tests/`): `supabase test db`
- Apply new migrations to the real project (once: `supabase login`, then `supabase link --project-ref <ref>`, both in your own terminal):
  `supabase db push --remote --dry-run` to preview, then `supabase db push --remote`

Never edit a migration that has already run; write a new one instead.

## Project structure

- `apps/web`: Next.js website and API
- `packages/shared`: shared types and Zod schemas
- `supabase/`: database migrations, tests and local Supabase config
- `docs/`: dev log, bug log, decisions

## Docs

- [Roadmap](TODO.md)
- [Dev log](docs/DEVLOG.md)
- [Bug log](docs/DEBUG.md)
- [Decisions](docs/decisions/)