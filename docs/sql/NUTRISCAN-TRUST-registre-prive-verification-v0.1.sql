-- Read-only structural checks for the NUTRISCAN TRUST private registry pilot.
-- Run only after the schema design has been reviewed and applied in a dedicated test project.
-- This file does not create, update or delete data.

select
  n.nspname as schema_name,
  has_schema_privilege('anon', n.oid, 'USAGE') as anon_has_schema_usage,
  has_schema_privilege('authenticated', n.oid, 'USAGE') as authenticated_has_schema_usage,
  has_schema_privilege('service_role', n.oid, 'USAGE') as service_role_has_schema_usage
from pg_namespace n
where n.nspname = 'nutriscan_trust_private';

select
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced,
  has_table_privilege('anon', c.oid, 'SELECT') as anon_can_select,
  has_table_privilege('authenticated', c.oid, 'SELECT') as authenticated_can_select,
  has_table_privilege('service_role', c.oid, 'SELECT') as service_role_can_select
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'nutriscan_trust_private'
  and c.relkind = 'r'
order by c.relname;

select
  event_object_table as table_name,
  trigger_name,
  action_timing,
  event_manipulation,
  action_statement
from information_schema.triggers
where trigger_schema = 'nutriscan_trust_private'
order by event_object_table, trigger_name;

select
  routine_name,
  security_type,
  routine_definition
from information_schema.routines
where routine_schema = 'nutriscan_trust_private'
order by routine_name;

select
  schemaname, tablename, policyname, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'nutriscan_trust_private'
order by tablename, policyname;

-- Expected: schema usage denied to anon/authenticated; RLS enabled on every table;
-- no policies for client roles; service_role has only the server-side grants;
-- append-only triggers exist on key_events, audit_events and registry_checkpoints.
