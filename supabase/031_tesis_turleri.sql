-- 031: Tesis türleri — Tesisler menüsünde tesisler tek tek değil türlere göre listelenir
-- Türler (assets/lib.js VENUE_KINDS ile aynı): kulturevi, akademi, kutuphane, muze, egitim, sivil, diger
alter table public.venues
  add column if not exists kind text not null default 'diger'
  check (kind in ('kulturevi','akademi','kutuphane','muze','egitim','sivil','diger'));
create index if not exists venues_kind_idx on public.venues (kind);

-- Mevcut tesisler: nilufer.bel.tr/kategoriler/tesisler kategorilerine göre
update public.venues set kind = 'kulturevi' where name in (
  'Nâzım Hikmet Kültürevi','Konak Kültürevi','Pancar Deposu','Uğur Mumcu Sahnesi','Meteor Balat Kültürevi','Misi Sanat Kahvesi',
  'Misi Sanatevi','İpek Evi','Gölyazı Kültürevi','Ürünlü Arı Evi','Ertan Ayçetin Bisikletevi','Üçpınar Evi','Galeri N');
update public.venues set kind = 'akademi' where name like '% Kadın ve Çocuk Akademisi';
update public.venues set kind = 'kutuphane' where name like '%Kütüphane%' or name like '%Yazıevi';
update public.venues set kind = 'muze' where name like '%Müze%' or name = 'Görükle Mübadele Evi';
update public.venues set kind = 'egitim' where name in ('NİLSEM','Nilüfer İnovasyon Merkezi','Nilüfer Sosyal Girişimcilik Merkezi','Atölye Nilüfer Kodlama ve Beceri Atölyeleri');
update public.venues set kind = 'sivil' where name in ('Nilüfer Kent Konseyi','Nilüfer Kent Konseyi Çocuk Meclisi','Nilüfer Dernekler Yerleşkesi','Karaman Dernekler Yerleşkesi','SDE ve Kooperatifçilik Destekleme Merkezi','NAYDEM');
