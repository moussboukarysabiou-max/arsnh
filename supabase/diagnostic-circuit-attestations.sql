-- ARSNH — Diagnostic intégral du circuit des attestations
-- Version : 1.0 | Lecture seule | 29 décembre 2026
-- À exécuter EN UNE SEULE FOIS dans Supabase > SQL Editor.
-- Ce script ne crée, ne modifie et ne supprime aucune donnée.
-- Il retourne un document JSON unique pour permettre de construire ensuite
-- une migration compatible avec le schéma réellement installé.

select jsonb_pretty(
  jsonb_build_object(
    'generated_at', now(),
    'tables', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'schema', c.table_schema,
          'table', c.table_name,
          'columns', (
            select coalesce(jsonb_agg(
              jsonb_build_object(
                'name', col.column_name,
                'type', col.data_type,
                'udt', col.udt_name,
                'nullable', col.is_nullable,
                'default', col.column_default
              ) order by col.ordinal_position
            ), '[]'::jsonb)
            from information_schema.columns col
            where col.table_schema = c.table_schema
              and col.table_name = c.table_name
          ),
          'constraints', (
            select coalesce(jsonb_agg(
              jsonb_build_object(
                'name', tc.constraint_name,
                'type', tc.constraint_type
              ) order by tc.constraint_name
            ), '[]'::jsonb)
            from information_schema.table_constraints tc
            where tc.table_schema = c.table_schema
              and tc.table_name = c.table_name
          ),
          'rls_enabled', coalesce((
            select cls.relrowsecurity
            from pg_class cls
            join pg_namespace ns on ns.oid = cls.relnamespace
            where ns.nspname = c.table_schema
              and cls.relname = c.table_name
          ), false)
        ) order by c.table_name
      ), '[]'::jsonb)
      from information_schema.tables c
      where c.table_schema = 'public'
        and c.table_type = 'BASE TABLE'
        and (
          c.table_name ilike '%attest%'
          or c.table_name ilike '%certif%'
          or c.table_name ilike '%access_role%'
          or c.table_name ilike '%enroll%'
          or c.table_name = 'profiles'
          or c.table_name = 'departments'
        )
    ),
    'policies', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'table', schemaname || '.' || tablename,
          'policy', policyname,
          'command', cmd,
          'roles', roles,
          'using', qual,
          'with_check', with_check
        ) order by tablename, policyname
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
          'id', id,
          'name', name,
          'public', public,
          'file_size_limit', file_size_limit,
          'allowed_mime_types', allowed_mime_types
        ) order by id
      ), '[]'::jsonb)
      from storage.buckets
      where id ilike '%attest%' or id ilike '%certif%'
    ),
    'admin_roles_summary', (
      select jsonb_build_object(
        'active_admin_count', count(*) filter (where role = 'admin' and active = true),
        'active_department_manager_count', count(*) filter (where role = 'department_manager' and active = true),
        'active_learner_count', count(*) filter (where role = 'learner' and active = true)
      )
      from public.arsnh_access_roles
    )
  )
) as diagnostic_arsnh_attestations;
