-- 030: Nilüfer'de çatı sitesi — birimler (müdürlükler) konu menüsünde
-- * menu_name: üst menüde ve kartlarda görünen kısa ad (ör. "Kültür-Sanat"); boşsa müdürlük adı kullanılır
-- * color: birimin rengi (menüdeki nokta, etkinlik kartlarındaki şerit)
-- * descr: birim sayfasının başlığı altında görünen kısa açıklama
-- * is_active: kapalı birim menüde görünmez (kayıtları ve etkinlikleri silinmez)
-- Yazma yetkileri 002'deki departments_admin_* kurallarıyla aynı kalır (yalnız genel yönetici).

alter table public.departments
  add column if not exists menu_name text check (menu_name is null or char_length(menu_name) between 2 and 40),
  add column if not exists color text not null default '#0092a8' check (color ~ '^#[0-9a-fA-F]{6}$'),
  add column if not exists descr text check (descr is null or char_length(descr) <= 300),
  add column if not exists is_active boolean not null default true;

update public.departments
   set menu_name = 'Kültür-Sanat',
       descr = coalesce(descr, 'Atölyeler, kurslar, konserler, tiyatro ve sinema; Kültür ve Sosyal İşler Müdürlüğü etkinlikleri.')
 where name ilike 'Kültür%' and menu_name is null;
