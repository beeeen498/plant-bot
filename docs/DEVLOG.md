# Dev log

What was done, session by session. Newest entry at the top.

Format:

## YYYY-MM-DD — short title

- Built: what changed (issue/PR numbers)
- Learned: new concepts
- Problems: what went wrong and how it was fixed (link DEBUG entries)
- Next: the next step

---

## 2026-12-01 — plants table, first migration (#2)

- Built: Supabase CLI set up in `supabase/`; first migration creates `plants` (user_id with cascade and default auth.uid(), location_type check: ground / raised_bed / pot, index on user_id, RLS with 4 policies, updated_at trigger); pgTAP test with 9 checks in `supabase/tests/`; pushed to production; README and CLAUDE.md database sections (#2)
- Learned: migrations, column types (uuid, timestamptz), check vs enum, foreign keys and on delete cascade, indexes, RLS (using vs with check, to authenticated, (select auth.uid())), triggers and `new`, search_path, pgTAP, breaking a test on purpose to prove it can fail, CLI v3 targets local unless `--remote`
- Problems: `supabase login` failed through the `!` prefix (see DEBUG.md); the database password wasn't needed after all, link used the login token
- Next: decide the order: a thin login → plants API → plant list page slice first, or care_rules and activity_log first

## 2026-12-01 — Global workflow setup + template standards
- Built: global CLAUDE.md, project-workflow skill (backed up in claude-config), project-template repo; Plant Bot now has PR/issue templates, CI, Dependabot, Claude settings, docs structure (#3, #4)
- Learned: PATH, devEngines, token scopes, .gitignore allowlists, GitHub Actions basics, squash merge
- Problems: context7 blocked by devEngines; `code` missing from PATH (see DEBUG.md)
- Next: the plants table (labels, milestones and protecting main dropped later that day: solo workflow)
