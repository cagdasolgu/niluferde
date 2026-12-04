// Tesisler sayfası: türlere göre (tesisler.html?tur=<tür>) kartlı liste
import { sb, $, esc, errMsg, mountChrome, initAccount, VENUE_KINDS, venueKindName, facilityCard } from './lib.js?v=74';

mountChrome('tesis');
initAccount();

const sp = new URLSearchParams(location.search);
let kind = sp.get('tur') || '';
const grid = $('#venueGrid');

const [ven, imgs, evs] = await Promise.all([
  sb.from('venues').select('id,name,address,phone,map_url,kind,sort').eq('is_active', true).order('sort').order('name'),
  sb.from('venue_images').select('venue_id,image_url,sort').order('sort').order('id'),
  sb.rpc('get_workshops'),
]);
if (ven.error) {
  grid.innerHTML = `<div class="empty">Tesisler yüklenemedi: ${esc(errMsg(ven.error))}</div>`;
} else {
  const venues = (ven.data || []).map((v) => ({ ...v, kind: v.kind || 'diger' }));
  const images = imgs.data || [], events = evs.data || [];
  const kinds = VENUE_KINDS.filter((k) => venues.some((v) => v.kind === k.key));
  if (kind && !kinds.some((k) => k.key === kind)) kind = '';

  const render = () => {
    $('#kindChips').innerHTML = [{ key: '', name: 'Tümü' }, ...kinds].map((k) => {
      const n = k.key ? venues.filter((v) => v.kind === k.key).length : venues.length;
      return `<button class="chip ${k.key === kind ? 'on' : ''}" data-kind="${k.key}">${esc(k.name)} <span class="qcount">(${n})</span></button>`;
    }).join('');
    $('#tTitle').textContent = kind ? venueKindName(kind) : 'Tesisler';
    document.title = `${kind ? venueKindName(kind) : 'Tesisler'} | Nilüfer'de`;
    const q = $('#tQ').value.trim().toLocaleLowerCase('tr');
    const list = venues.filter((v) => (!kind || v.kind === kind) && (!q || `${v.name} ${v.address || ''}`.toLocaleLowerCase('tr').includes(q)));
    const card = (v) => facilityCard(v, images.find((i) => i.venue_id === v.id), events.filter((e) => e.venue_id === v.id).length);
    if (!list.length) { grid.innerHTML = '<div class="empty">Aradığınız tesis bulunamadı.</div>'; return; }
    // "Tümü" seçiliyken türlere göre başlıklı bölümler
    grid.innerHTML = kind
      ? `<div class="grid fgrid">${list.map(card).join('')}</div>`
      : kinds.map((k) => {
        const items = list.filter((v) => v.kind === k.key);
        return items.length ? `<div class="vkind"><h2><a href="tesisler.html?tur=${k.key}" data-kind="${k.key}">${esc(k.name)}</a> <span class="muted">${items.length} tesis</span></h2>
          <div class="grid fgrid">${items.map(card).join('')}</div></div>` : '';
      }).join('');
  };
  const pick = (k) => {
    kind = k;
    const u = new URL(location.href); if (k) u.searchParams.set('tur', k); else u.searchParams.delete('tur');
    history.replaceState(null, '', u);
    render(); window.scrollTo({ top: 0, behavior: 'smooth' });
  };
  $('#kindChips').addEventListener('click', (e) => { const b = e.target.closest('[data-kind]'); if (b) pick(b.dataset.kind); });
  grid.addEventListener('click', (e) => { const a = e.target.closest('h2 [data-kind]'); if (a) { e.preventDefault(); pick(a.dataset.kind); } });
  $('#tQ').addEventListener('input', render);
  render();
}
