-- Pending email verification / OTP store for Delti
-- Run this in Supabase SQL editor (safe, non-destructive).
create table if not exists public.pending_verifications (
  email text primary key,
  code_hash text not null,
  expires_at timestamptz not null,
  user_data jsonb not null default '{}'::jsonb,
  attempts integer not null default 0,
  last_sent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_pending_verifications_expires_at
  on public.pending_verifications (expires_at);
