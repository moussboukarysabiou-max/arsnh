-- ARSNH — Diagnostic du circuit des attestations
-- Version 1.1 | Lecture seule | À exécuter en une seule fois dans Supabase SQL Editor.
-- Ce script ne crée, ne modifie et ne supprime aucune donnée.
-- Il décrit les tables, colonnes, contraintes, politiques RLS, fonctions et buckets concernés.

select jsonb_pretty(
  jsonb_build_object(
    'generated_at', now(),
    'tables', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'schema', t.table_schema,
          'table', t.table_name,
          'columns', (
            select coalesce(jsonb_agg(
              jsonb_build_object(
                'name', c.column_name,
                'type', c.data_type,
                'udt', c.udt_name,
                'nullable', c.is_nullable,
                'default', c.column_default
              ) order by c.ordinal_position
            ), '[]'::jsonb)
            from information_schema.columns c
            where c.table_schema = t.table_schema
              and c.table_name = t.table_name
          ),
          'constraints', (
            select coalesce(jsonb_agg(
              jsonb_build_object('name', tc.constraint_name, 'type', tc.constraint_type)
              order by tc.constraint_name
            ), '[]'::jsonb)
            from information_schema.table_constraints tc
            where tc.table_schema = t.table_schema
              and tc.table_name = t.table_name
          ),
          'rls_enabled', coalesce((
            select cl.relrowsecurity
            from pg_class cl
            join pg_namespace ns on ns.oid = cl.relnamespace
            where ns.nspname = t.table_schema and cl.relname = t.table_name
          ), false)
        ) order by t.table_name
      ), '[]'::jsonb)
      from information_schema.tables t
      where t.table_schema = 'public'
        and t.table_type = 'BASE TABLE'
        and (
          t.table_name ilike '%attest%'
          or t.table_name ilike '%certif%'
          or t.table_name ilike '%access_role%'
          or t.table_name ilike '%enroll%'
          or t.table_name in ('profiles','departments')
        )
    ),
    'policies', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'schema', schemaname, 'table', tablename, 'policy', policyname,
          'command', cmd, 'roles', roles, 'using', qual, 'with_check', with_check
        ) order by schemaname, tablename, policyname
      ), '[]'::jsonb)
      from pg_policies
      where schemaname in ('public','storage')
        and (
          tablename ilike '%attest%'
          or tablename ilike '%certif%'
          or tablename = 'objects'
        )
    ),
    'functions', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'name', p.proname,
          'arguments', pg_get_function_identity_arguments(p.oid),
          'returns', pg_get_function_result(p.oid),
          'security_definer', p.prosecdef
        ) order by p.proname
      ), '[]'::jsonb)
      from pg_proc p
      join pg_namespace n on n.oid = p.pronamespace
      where n.nspname = 'public'
        and (
          p.proname ilike '%attest%'
          or p.proname ilike '%certif%'
          or p.proname ilike '%course_progress%'
        )
    ),
    'storage_buckets', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'id', b.id, 'name', b.name, 'public', b.public,
          'file_size_limit', b.file_size_limit,
          'allowed_mime_types', b.allowed_mime_types
        ) order by b.id
      ), '[]'::jsonb)
      from storage.buckets b
      where b.id ilike '%attest%' or b.id ilike '%certif%'
    )
  )
) as diagnostic_arsnh_attestations;
