-- Bật cập nhật tức thì giữa các thiết bị (chạy lại nhiều lần vẫn an toàn)
do $$
declare t text;
begin
  foreach t in array array['koc_products','keyboard_orders','goods_orders','kb_settings'] loop
    if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;
select tablename from pg_publication_tables where pubname='supabase_realtime' and schemaname='public';
