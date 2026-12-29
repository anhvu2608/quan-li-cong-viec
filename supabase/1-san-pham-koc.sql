-- KOC Manager Cloud: chạy toàn bộ SQL này trong Supabase > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.koc_products (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  product text not null,
  brand text not null,
  request_status text not null default 'Chưa xin',
  delivery_status text not null default 'Chưa nhận',
  received_date date,
  content_status text not null default 'Chưa thực hiện',
  filming_deadline date,
  posting_status text not null default 'Chưa đăng',
  posting_deadline date,
  post_link text,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.koc_products enable row level security;

drop policy if exists "Users can view own KOC products" on public.koc_products;
create policy "Users can view own KOC products"
on public.koc_products for select to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert own KOC products" on public.koc_products;
create policy "Users can insert own KOC products"
on public.koc_products for insert to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update own KOC products" on public.koc_products;
create policy "Users can update own KOC products"
on public.koc_products for update to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "Users can delete own KOC products" on public.koc_products;
create policy "Users can delete own KOC products"
on public.koc_products for delete to authenticated
using (auth.uid() = user_id);

create index if not exists koc_products_user_created_idx
on public.koc_products(user_id, created_at desc);

-- Dữ liệu được tách theo tài khoản đăng nhập; người dùng chỉ truy cập hàng của chính mình.

-- Quyền truy cập cho người dùng đã đăng nhập
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.koc_products to authenticated;
