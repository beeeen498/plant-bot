-- Tests for the plants table: Row Level Security, defaults, the location_type rule
-- and the updated_at trigger. Run with: supabase test db
-- Everything runs inside one transaction and is rolled back at the end.

begin;

create extension if not exists pgtap with schema extensions;

select plan(9);

-- Setup (as admin): two users, one plant each.
-- Alice's plant starts with an old updated_at so the trigger test can see it change.
insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'alice@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'bob@example.com');

insert into public.plants (id, user_id, name, location_type, gets_rain, updated_at) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'Alice tomato', 'ground', true, '2000-01-01'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '22222222-2222-2222-2222-222222222222', 'Bob basil', 'pot', false, now());

-- Act as Alice: a logged-in user, so RLS applies.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}', true);

-- 1
select is(
  (select count(*)::int from public.plants),
  1,
  'Alice sees only her own plant'
);

-- 2
insert into public.plants (name, location_type, gets_rain) values ('Alice pepper', 'raised_bed', true);
select is(
  (select user_id from public.plants where name = 'Alice pepper'),
  '11111111-1111-1111-1111-111111111111'::uuid,
  'A new plant belongs to the logged-in user by default'
);

-- 3
select throws_ok(
  $$ insert into public.plants (user_id, name, location_type, gets_rain)
     values ('22222222-2222-2222-2222-222222222222', 'Fake plant', 'pot', true) $$,
  '42501',
  null,
  'Alice cannot add a plant for Bob'
);

-- 4
select throws_ok(
  $$ update public.plants set user_id = '22222222-2222-2222-2222-222222222222'
     where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' $$,
  '42501',
  null,
  'Alice cannot give her plant to Bob'
);

-- 5
select throws_ok(
  $$ insert into public.plants (name, location_type, gets_rain) values ('Typo plant', 'grond', true) $$,
  '23514',
  null,
  'location_type only accepts ground, raised_bed or pot'
);

-- Alice tries to change and delete Bob's plant, and edits her own (checked below as admin).
update public.plants set name = 'Hacked' where id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
delete from public.plants where id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
update public.plants set name = 'Alice cherry tomato' where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

-- Back to admin, who can see every row, to check what really happened.
reset role;

-- 6
select is(
  (select name from public.plants where id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb'),
  'Bob basil',
  'Alice cannot edit Bob''s plant'
);

-- 7
select is(
  (select count(*)::int from public.plants where id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb'),
  1,
  'Alice cannot delete Bob''s plant'
);

-- 8
select ok(
  (select updated_at > '2000-01-01' from public.plants where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'),
  'Editing a plant updates updated_at'
);

-- 9: a visitor who is not logged in.
set local role anon;
select set_config('request.jwt.claims', '', true);
select is(
  (select count(*)::int from public.plants),
  0,
  'Visitors who are not logged in see no plants'
);

reset role;

select * from finish();

rollback;
