-- Repair jsonb values that were saved as a JSON *string* before commit b39db43 (2026-11-30).
-- On the live site the database driver encoded jsonb parameters twice, so e.g. settings.admin_alerts was stored as
-- "{\"emails\":[...]}" (text) instead of {"emails":[...]}. This unwraps such values in every public jsonb column.
-- Real text values ("14:00", "first", the promo strip) are left alone: only text that is itself a JSON
-- object, array, true/false/null or a number is unwrapped. Safe to run more than once.

create temp table if not exists _json_repair (tbl text, col text, fixed int);
truncate _json_repair;

do $repair$
declare
  r record;
  n int;
begin
  for r in
    select c.table_name, c.column_name
      from information_schema.columns c
      join information_schema.tables t on t.table_schema = c.table_schema and t.table_name = c.table_name
     where c.table_schema = 'public' and c.data_type = 'jsonb' and t.table_type = 'BASE TABLE'
  loop
    begin
      execute format(
        $q$update public.%1$I set %2$I = (%2$I #>> '{}')::jsonb
            where jsonb_typeof(%2$I) = 'string'
              and (%2$I #>> '{}') ~ '^\s*(\{.*\}|\[.*\]|true|false|null|-?[0-9]+(\.[0-9]+)?)\s*$'$q$,
        r.table_name, r.column_name);
      get diagnostics n = row_count;
      insert into _json_repair values (r.table_name, r.column_name, n);
    exception when others then
      -- e.g. an append-only table that refuses updates: report it and carry on with the others.
      insert into _json_repair values (r.table_name, r.column_name || ' (skipped: ' || sqlerrm || ')', 0);
    end;
  end loop;
end
$repair$;

select tbl, col, fixed from _json_repair where fixed > 0 or col like '%skipped%' order by tbl, col;
