-- 032: Ana sayfa hizmet kartları (spor.nilufer.bel.tr'deki gibi afişin altında kayan, fotoğraflı kartlar)
-- Yönetim Paneli → Ana Sayfa Kartları'ndan eklenir, sıralanır, gizlenir.
create table if not exists public.home_cards (
  id bigint generated always as identity primary key,
  title text not null check (char_length(title) between 2 and 60),
  subtitle text check (subtitle is null or char_length(subtitle) <= 80),
  image_url text,
  href text not null check (href ~* '^(https://|[a-z0-9_-]+\.html)'),
  sort int not null default 0,
  is_active boolean not null default true,
  updated_at timestamptz not null default now()
);
alter table public.home_cards enable row level security;
create policy "home_cards_read" on public.home_cards for select using (is_active or (select public.is_admin()));
create policy "home_cards_admin_ins" on public.home_cards for insert with check ((select public.is_admin()));
create policy "home_cards_admin_upd" on public.home_cards for update using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "home_cards_admin_del" on public.home_cards for delete using ((select public.is_admin()));
grant select on public.home_cards to anon, authenticated;
grant insert, update, delete on public.home_cards to authenticated;

insert into public.home_cards (title, subtitle, image_url, href, sort)
select * from (values
  ('Ücretsiz Atölyeler', 'Kısa dönem kurs ve atölyeler', 'https://www.nilufer.bel.tr/i/bursanin/435.jpg', 'ucretsiz.html', 1),
  ('Sanat Eğitimleri', 'Uzun dönem, aylık ücretli', 'https://www.nilufer.bel.tr/i/fotogaleri/9890/sanatevi%20(5).jpg', 'atolyeler.html', 2),
  ('Kültür-Sanat Etkinlikleri', 'Sinema, tiyatro, konser', 'https://www.nilufer.bel.tr/i/fotogaleri/919/ugur-mumcu-sahnesi.JPG', 'etkinlikler.html', 3),
  ('Tesis Rezervasyonu', 'Salon ve stüdyo', 'https://www.nilufer.bel.tr/i/bursanin/48.jpg', 'rezervasyon.html', 4),
  ('Kadın ve Çocuk Akademileri', '8 akademi', 'https://www.nilufer.bel.tr/i/bursanin/400.jpg', 'tesisler.html?tur=akademi', 5),
  ('Kütüphaneler', 'Kütüphaneler ve yazıevleri', 'https://www.nilufer.bel.tr/i/fotogaleri/9495/koza%202.jpg', 'tesisler.html?tur=kutuphane', 6),
  ('Müzeler', 'Beş müze', 'https://www.nilufer.bel.tr/i/bursanin/432.jpg', 'tesisler.html?tur=muze', 7)
) v(title, subtitle, image_url, href, sort)
where not exists (select 1 from public.home_cards);
