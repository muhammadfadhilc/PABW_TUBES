-- Hanya membaca metadata, tanpa membaca identitas, foto, sandi atau token.
SELECT c.relname AS tabel, c.relrowsecurity AS rls_aktif,
 has_table_privilege('anon',c.oid,'SELECT') AS anon_select,
 has_table_privilege('authenticated',c.oid,'SELECT') AS authenticated_select
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname='public' AND c.relkind='r' ORDER BY 1;
SELECT table_name, column_name, data_type, is_nullable FROM information_schema.columns
WHERE table_schema='public' ORDER BY table_name,ordinal_position;
SELECT conrelid::regclass AS tabel, conname, pg_get_constraintdef(oid) AS aturan
FROM pg_constraint WHERE connamespace='public'::regnamespace ORDER BY 1,2;
SELECT tablename, policyname, roles, cmd FROM pg_policies WHERE schemaname='public';
