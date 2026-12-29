create table if not exists public.keyboard_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  customer text,
  contact text,
  price numeric default 0,
  deposit numeric default 0,
  rate numeric default 0,
  status text default 'Đang đặt',
  due_date date,
  parts jsonb default '[]'::jsonb,
  note text,
  created_at timestamptz default now()
);
alter table public.keyboard_orders enable row level security;
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.keyboard_orders to authenticated;
drop policy if exists "own orders select" on public.keyboard_orders;
create policy "own orders select" on public.keyboard_orders for select to authenticated using (auth.uid() = user_id);
drop policy if exists "own orders insert" on public.keyboard_orders;
create policy "own orders insert" on public.keyboard_orders for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "own orders update" on public.keyboard_orders;
create policy "own orders update" on public.keyboard_orders for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "own orders delete" on public.keyboard_orders;
create policy "own orders delete" on public.keyboard_orders for delete to authenticated using (auth.uid() = user_id);
create index if not exists keyboard_orders_user_created_idx on public.keyboard_orders(user_id, created_at desc);

-- Tỉ giá chung cho tất cả đơn
create table if not exists public.kb_settings (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  rate numeric not null default 3600
);
alter table public.kb_settings enable row level security;
grant select, insert, update on public.kb_settings to authenticated;
drop policy if exists "own settings" on public.kb_settings;
create policy "own settings" on public.kb_settings for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ===== Bản cập nhật mới (chạy lại cả file này là an toàn) =====
-- Thêm cột "Ngày nhận đơn" cho đơn custom phím
alter table public.keyboard_orders add column if not exists order_date date;

-- Bảng "Đơn order"
create table if not exists public.goods_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  receiver text,
  contact text,
  price numeric default 0,
  deposit numeric default 0,
  goods_value numeric default 0,
  cost_cny numeric default 0,
  cost_vnd numeric default 0,
  rate numeric default 0,
  order_date date,
  due_date date,
  status text default 'Mới nhận',
  note text,
  created_at timestamptz default now()
);
alter table public.goods_orders enable row level security;
grant select, insert, update, delete on public.goods_orders to authenticated;
drop policy if exists "own goods select" on public.goods_orders;
create policy "own goods select" on public.goods_orders for select to authenticated using (auth.uid() = user_id);
drop policy if exists "own goods insert" on public.goods_orders;
create policy "own goods insert" on public.goods_orders for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "own goods update" on public.goods_orders;
create policy "own goods update" on public.goods_orders for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "own goods delete" on public.goods_orders;
create policy "own goods delete" on public.goods_orders for delete to authenticated using (auth.uid() = user_id);
create index if not exists goods_orders_user_created_idx on public.goods_orders(user_id, created_at desc);
