-- NUTRISCAN TRUST private registry pilot
-- Design migration v0.1. NOT EXECUTED against any Supabase project.
-- Apply only after choosing a dedicated NUTRISCAN environment and reviewing the security model.
begin;

create schema if not exists nutriscan_trust_private;
revoke all on schema nutriscan_trust_private from public, anon, authenticated;
grant usage on schema nutriscan_trust_private to service_role;

create table if not exists nutriscan_trust_private.registry_keys (
  key_id text primary key check (key_id ~ '^[A-Za-z0-9_-]{12,80}$'),
  algorithm text not null default 'Ed25519' check (algorithm = 'Ed25519'),
  public_key_b64url text not null check (public_key_b64url ~ '^[A-Za-z0-9_-]{43}$'),
  fingerprint_sha256 text not null unique check (fingerprint_sha256 ~ '^[a-f0-9]{64}$'),
  subject_label text,
  identity_status text not null default 'unverified'
    check (identity_status in ('unverified','pending','verified','rejected')),
  key_status text not null default 'pending'
    check (key_status in ('pending','active','suspended','revoked','expired')),
  valid_from timestamptz,
  valid_until timestamptz,
  submitted_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (valid_until is null or valid_from is null or valid_until > valid_from)
);

create table if not exists nutriscan_trust_private.key_events (
  event_id bigint generated always as identity primary key,
  key_id text not null references nutriscan_trust_private.registry_keys(key_id),
  event_type text not null check (event_type in
    ('KEY_SUBMITTED','IDENTITY_VERIFIED','IDENTITY_REJECTED','KEY_ACTIVATED',
     'KEY_SUSPENDED','KEY_REVOKED','KEY_ROTATED','KEY_EXPIRED','KEY_CORRECTED')),
  event_at timestamptz not null default now(),
  actor_user_id uuid references auth.users(id) on delete set null,
  actor_role text not null,
  reason text,
  event_payload jsonb not null default '{}'::jsonb
);

create table if not exists nutriscan_trust_private.proofs (
  proof_id uuid primary key default gen_random_uuid(),
  schema_version text not null check (schema_version = 'nutriscan.trust-proof.v2'),
  manifest_sha256 text not null check (manifest_sha256 ~ '^[a-f0-9]{64}$'),
  source_sha256 text not null check (source_sha256 ~ '^[a-f0-9]{64}$'),
  trace_sha256 text not null check (trace_sha256 ~ '^[a-f0-9]{64}$'),
  key_id text not null references nutriscan_trust_private.registry_keys(key_id),
  key_fingerprint_sha256 text not null check (key_fingerprint_sha256 ~ '^[a-f0-9]{64}$'),
  technical_status text not null default 'received'
    check (technical_status in ('received','verified','invalid','review_required')),
  project_label text,
  territory_label text,
  received_at timestamptz not null default now(),
  registered_by uuid references auth.users(id) on delete set null
);

create table if not exists nutriscan_trust_private.registry_checkpoints (
  checkpoint_id bigint generated always as identity primary key,
  sequence_no bigint not null unique check (sequence_no > 0),
  created_at_server timestamptz not null default now(),
  previous_checkpoint_sha256 text check (previous_checkpoint_sha256 is null or previous_checkpoint_sha256 ~ '^[a-f0-9]{64}$'),
  event_root_sha256 text not null check (event_root_sha256 ~ '^[a-f0-9]{64}$'),
  canonicalization_version text not null,
  service_key_id text not null,
  signature_b64url text not null,
  export_uri text,
  created_by text not null
);

create index if not exists registry_keys_status_idx
  on nutriscan_trust_private.registry_keys (key_status, identity_status);
create index if not exists key_events_key_time_idx
  on nutriscan_trust_private.key_events (key_id, event_at desc);
create index if not exists proofs_key_received_idx
  on nutriscan_trust_private.proofs (key_id, received_at desc);
create index if not exists checkpoints_sequence_idx
  on nutriscan_trust_private.registry_checkpoints (sequence_no desc);

-- RLS is enabled even though this schema is not exposed through the Data API.
alter table nutriscan_trust_private.registry_keys enable row level security;
alter table nutriscan_trust_private.key_events enable row level security;
alter table nutriscan_trust_private.proofs enable row level security;
alter table nutriscan_trust_private.registry_checkpoints enable row level security;

-- No policies for anon/authenticated: all client-side access is denied.
-- Trusted server-side operations use service_role only; never ship its key to a browser.
revoke all on all tables in schema nutriscan_trust_private from public, anon, authenticated;
grant select, insert, update on nutriscan_trust_private.registry_keys to service_role;
grant select, insert on nutriscan_trust_private.key_events to service_role;
grant select, insert, update on nutriscan_trust_private.proofs to service_role;
grant select, insert on nutriscan_trust_private.registry_checkpoints to service_role;
grant usage, select on all sequences in schema nutriscan_trust_private to service_role;

-- Audit events are append-only. They intentionally store metadata, not identity documents or raw nutrition data.
create table if not exists nutriscan_trust_private.audit_events (
  audit_id bigint generated always as identity primary key,
  table_name text not null,
  record_key text not null,
  operation text not null check (operation in ('INSERT','UPDATE')),
  occurred_at timestamptz not null default now(),
  db_actor text not null default current_user,
  auth_user_id uuid,
  old_state jsonb,
  new_state jsonb
);
alter table nutriscan_trust_private.audit_events enable row level security;
revoke all on nutriscan_trust_private.audit_events from public, anon, authenticated;
grant select, insert on nutriscan_trust_private.audit_events to service_role;
grant usage, select on sequence nutriscan_trust_private.audit_events_audit_id_seq to service_role;

create or replace function nutriscan_trust_private.reject_append_only_mutation()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  raise exception 'append-only record: % is forbidden', tg_op
    using errcode = '55000';
end;
$$;

create or replace function nutriscan_trust_private.write_audit_event()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_key text;
begin
  if tg_table_name = 'registry_keys' then
    v_key := coalesce(new.key_id, old.key_id);
  else
    v_key := coalesce(new.proof_id::text, old.proof_id::text);
  end if;

  insert into nutriscan_trust_private.audit_events
    (table_name, record_key, operation, db_actor, auth_user_id, old_state, new_state)
  values
    (tg_table_name, v_key, tg_op, current_user, auth.uid(),
     case when tg_op = 'UPDATE' then to_jsonb(old) else null end,
     case when tg_op = 'INSERT' then to_jsonb(new) else to_jsonb(new) end);
  return new;
end;
$$;

drop trigger if exists registry_keys_audit on nutriscan_trust_private.registry_keys;
create trigger registry_keys_audit
after insert or update on nutriscan_trust_private.registry_keys
for each row execute function nutriscan_trust_private.write_audit_event();

drop trigger if exists proofs_audit on nutriscan_trust_private.proofs;
create trigger proofs_audit
after insert or update on nutriscan_trust_private.proofs
for each row execute function nutriscan_trust_private.write_audit_event();

drop trigger if exists key_events_no_mutation on nutriscan_trust_private.key_events;
create trigger key_events_no_mutation
before update or delete on nutriscan_trust_private.key_events
for each row execute function nutriscan_trust_private.reject_append_only_mutation();

drop trigger if exists audit_events_no_mutation on nutriscan_trust_private.audit_events;
create trigger audit_events_no_mutation
before update or delete on nutriscan_trust_private.audit_events
for each row execute function nutriscan_trust_private.reject_append_only_mutation();

drop trigger if exists checkpoints_no_mutation on nutriscan_trust_private.registry_checkpoints;
create trigger checkpoints_no_mutation
before update or delete on nutriscan_trust_private.registry_checkpoints
for each row execute function nutriscan_trust_private.reject_append_only_mutation();

commit;
