-- 029: Nilüfer Sanat (kultur) canlı veritabanında olup depo dosyalarında olmayan son düzeltmeler.
-- Nilüfer'de kopyası 001–028 dosyalarından kurulduktan sonra şema karşılaştırmasında bulunan farklar.

CREATE OR REPLACE FUNCTION public.artist_app_notify()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare m record; st public.artist_settings;
begin
  if tg_op = 'INSERT' then
    insert into public.artist_app_events (app_id, status) values (new.id, 'alindi');
    select * into m from public.artist_mail(new, 'alindi');
    insert into public.email_outbox (to_email, subject, body, kind, artist_app_id) values (new.contact_email, m.subject, m.body, 'sanatci_alindi', new.id);
    select * into st from public.artist_settings where id = 1;
    if st.notify_email is not null then
      select * into m from public.artist_mail(new, 'birim');
      insert into public.email_outbox (to_email, subject, body, kind, artist_app_id) values (st.notify_email, m.subject, m.body, 'sanatci_birim', new.id);
    end if;
  elsif new.status is distinct from old.status
        and not (old.status = 'ek_bilgi' and new.status = 'inceleniyor') then
    select * into m from public.artist_mail(new, new.status);
    insert into public.email_outbox (to_email, subject, body, kind, artist_app_id) values (new.contact_email, m.subject, m.body, 'sanatci_' || new.status, new.id);
  end if;
  return null;
end $function$
;

CREATE OR REPLACE FUNCTION public.hall_app_notify()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare m record; st public.hall_settings;
begin
  if tg_op = 'INSERT' then
    insert into public.hall_app_events (app_id, status, note) values (new.id, 'alindi', null);
    select * into m from public.hall_mail(new, 'alindi');
    insert into public.email_outbox (to_email, subject, body, kind, app_id) values (new.contact_email, m.subject, m.body, 'alindi', new.id);
    select * into st from public.hall_settings where id = 1;
    if st.notify_email is not null then
      select * into m from public.hall_mail(new, 'birim');
      insert into public.email_outbox (to_email, subject, body, kind, app_id) values (st.notify_email, m.subject, m.body, 'birim', new.id);
    end if;
  elsif new.status is distinct from old.status
        and not (old.status = 'ek_bilgi' and new.status = 'inceleniyor') then
    select * into m from public.hall_mail(new, new.status);
    insert into public.email_outbox (to_email, subject, body, kind, app_id) values (new.contact_email, m.subject, m.body, new.status, new.id);
  end if;
  return null;
end $function$
;

CREATE OR REPLACE FUNCTION public.plan_items_series()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  if tg_op = 'INSERT' then
    new.series_key := coalesce(new.series_key, public.plan_series_key(new.title));
  elsif new.title is distinct from old.title and old.series_key is not distinct from public.plan_series_key(old.title) then
    new.series_key := public.plan_series_key(new.title);
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.program_to_workshops()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  update public.workshops set program_id = program_id where program_id = new.id;
  return null;
end;
$function$
;

CREATE INDEX IF NOT EXISTS external_events_department_idx ON public.external_events USING btree (department_id);

revoke truncate on public.external_events from anon, authenticated;
