(() => {
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const rupee = n => '₹' + Number(n).toLocaleString('en-IN');
  const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
  const ic = (id, cls = 'i') => `<svg class="${cls}"><use href="#${id}"/></svg>`;
  const initials = n => String(n).split(/\s+/).filter(Boolean).slice(0, 2).map(w => w[0].toUpperCase()).join('');
  const PALETTE = ['#0d4a43','#b8421f','#1d4f80','#7a5300','#6c5ce7','#2f8f74'];
  const colorFor = s => PALETTE[[...String(s)].reduce((a, c) => a + c.charCodeAt(0), 0) % PALETTE.length];

  /* Admin email. Change this to yours. The page is visible to anyone, so this is a demo sign-in until real login is added. */
  const ADMIN_EMAIL = 'admin@yourdomain.com';

  const SPECIES = ['Dog','Cat','Bird','Rabbit'];
  const GENDERS = ['Female','Male'];
  const LISTING_TYPES = [['sale','For sale'],['adopt','Adoption'],['mating','Mating']];
  const SPECIES_COLOR = {Dog:'#2f8f74', Cat:'#e8674a', Bird:'#4f7fc0', Rabbit:'#c2578a'};
  const TYPE = {sale:'For sale', adopt:'Adopt', mating:'Mating'};
  const AREAS = ['Madhurawada','Siripuram','Gajuwaka','MVP Colony','Other areas'];
  const SHOP_TYPES = ['Pet shop','Breeder','Shelter'];
  const SLOTS = ['9:00 am','11:30 am','3:00 pm','5:30 pm'];
  const opts = (arr, val) => arr.map(x => {
    const [v, t] = Array.isArray(x) ? x : [x, x];
    return `<option value="${esc(v)}" ${v === val ? 'selected' : ''}>${esc(t)}</option>`;
  }).join('');

  /* ---------- sample data (shown in the app, not stored, cannot be edited) ---------- */
  const SAMPLE_SELLERS = [
    {id:'s1', name:'Vizag Pet Palace', type:'Pet shop', area:'Madhurawada', rating:4.8, reviews:212, verified:true, years:9, color:'#0d4a43', sample:true},
    {id:'s2', name:'Coastal Kennels', type:'Breeder', area:'Siripuram', rating:4.7, reviews:138, verified:true, years:12, color:'#b8421f', sample:true},
    {id:'s3', name:'Gajuwaka Animal Rescue', type:'Shelter', area:'Gajuwaka', rating:4.9, reviews:95, verified:true, years:6, color:'#1d4f80', sample:true},
    {id:'s4', name:'MVP Cat Cottage', type:'Pet shop', area:'MVP Colony', rating:4.6, reviews:74, verified:false, years:4, color:'#7a5300', sample:true}
  ];
  const SAMPLE_LISTINGS = [
    {id:'l1', name:'Labrador puppy', breed:'Labrador Retriever', species:'Dog', age:'8 weeks', gender:'Female', type:'sale', price:18000, seller:'s1', area:'Madhurawada', vaccinated:true, photo:'https://images.pexels.com/photos/7788603/pexels-photo-7788603.jpeg', details:'', status:'live', sample:true},
    {id:'l2', name:'Rescue kitten', breed:'Indian Domestic Cat', species:'Cat', age:'4 months', gender:'Male', type:'adopt', price:0, seller:'s3', area:'Gajuwaka', vaccinated:false, photo:'https://images.pexels.com/photos/7193186/pexels-photo-7193186.jpeg', details:'', status:'live', sample:true},
    {id:'l3', name:'Calico cat', breed:'Calico', species:'Cat', age:'2 years', gender:'Female', type:'mating', price:0, fee:'Fee on request', seller:'s4', area:'MVP Colony', vaccinated:true, photo:'https://images.pexels.com/photos/19834943/pexels-photo-19834943.jpeg', details:'', status:'live', sample:true},
    {id:'l4', name:'Toy poodle puppy', breed:'Toy Poodle', species:'Dog', age:'3 months', gender:'Male', type:'sale', price:28000, seller:'s2', area:'Siripuram', vaccinated:true, photo:'https://images.pexels.com/photos/9191500/pexels-photo-9191500.jpeg', details:'', status:'live', sample:true},
    {id:'l5', name:'Golden Retriever', breed:'Golden Retriever', species:'Dog', age:'1 year', gender:'Male', type:'mating', price:0, fee:'Fee on request', seller:'s2', area:'Siripuram', vaccinated:true, photo:'', details:'', status:'live', sample:true},
    {id:'l6', name:'Hand-reared parrot', breed:'Ringneck', species:'Bird', age:'1 year', gender:'Male', type:'sale', price:6500, seller:'s4', area:'MVP Colony', vaccinated:false, photo:'', details:'', status:'live', sample:true},
    {id:'l7', name:'Tabby kitten', breed:'Tabby', species:'Cat', age:'10 weeks', gender:'Female', type:'sale', price:4500, seller:'s4', area:'MVP Colony', vaccinated:true, photo:'', details:'', status:'live', sample:true},
    {id:'l8', name:'Holland lop rabbit', breed:'Holland Lop', species:'Rabbit', age:'5 months', gender:'Female', type:'adopt', price:0, seller:'s3', area:'Gajuwaka', vaccinated:true, photo:'', details:'', status:'live', sample:true}
  ];
  const PRODUCTS = [
    {id:1, name:'Chicken & Rice Adult Dog Food 3kg', cat:'Food', icon:'i-sack', color:'#2f8f74', price:1249, sub:true},
    {id:2, name:'Puppy Starter Kibble 1.5kg', cat:'Food', icon:'i-sack', color:'#ff8a6b', price:899, sub:true},
    {id:3, name:'Clumping Cat Litter 5L', cat:'Litter', icon:'i-drop', color:'#7aa7e0', price:549, sub:true},
    {id:4, name:'Dental Chew Sticks 200g', cat:'Treats', icon:'i-bone', color:'#ffc53d', price:349, sub:false},
    {id:5, name:'Rope and Ball Play Set', cat:'Toys', icon:'i-ball', color:'#e26f9a', price:399, sub:false},
    {id:6, name:'Orthopaedic Dog Bed, Medium', cat:'Beds', icon:'i-bed', color:'#6c5ce7', price:1899, sub:false},
    {id:7, name:'Joint Care Supplement, 60 chews', cat:'Health', icon:'i-plus-c', color:'#0d4a43', price:799, sub:true}
  ];
  const SERVICES = [
    {name:'Vet visit', desc:'Clinic or home visit, with vaccine reminders', from:'₹399', icon:'i-syringe', bg:'#d7f1e6', fg:'#0d4a43'},
    {name:'Groomer', desc:'Bath, trim and nail care at home or salon', from:'₹499', icon:'i-scissor', bg:'#ffe3d9', fg:'#b8421f'},
    {name:'Boarding', desc:'Safe stays for travel and festival weeks', from:'₹699/day', icon:'i-house', bg:'#d6eafc', fg:'#1d4f80'},
    {name:'Pet taxi', desc:'Comfortable rides to the vet or across town', from:'₹249/ride', icon:'i-car', bg:'#fff1c2', fg:'#7a5300'}
  ];

  /* ---------- state ---------- */
  let RECS = [];
  let SELLERS = [], LISTINGS = [];
  const DB = { local: false };
  const S = { cart:{}, sub:false, shopCat:'All', shopQ:'', petTab:'all', petSp:'All', petQ:'', slot:null, view:'home', fav:{}, user:null, admTab:'listings' };

  const sellerById = id => SELLERS.find(s => s.id === id);
  const me = () => S.user && S.user.role === 'seller' ? sellerById(S.user.id) : null;
  const priceOf = p => S.sub && p.sub ? Math.round(p.price * .9) : p.price;
  const count = () => Object.values(S.cart).reduce((a, b) => a + b, 0);
  const total = () => PRODUCTS.reduce((a, p) => a + (S.cart[p.id] || 0) * priceOf(p), 0);
  const priceTxt = l => l.type === 'sale' ? rupee(l.price) : l.type === 'adopt' ? 'Free adoption' : (l.fee || 'Fee on request');
  const canManage = l => !!l.rec && !!S.user && (S.user.role === 'admin' || (S.user.role === 'seller' && l.seller === S.user.id));
  const visible = l => l.status !== 'hidden' || canManage(l);
  const media = l => `<div class="tile" style="background:${SPECIES_COLOR[l.species] || '#0d4a43'}">${l.photo ? `<img src="${esc(l.photo)}" alt="${esc(l.name)}" onerror="this.remove()">` : ic('i-paw', 'i pw')}</div>`;
  const thumb = l => `<div class="thumb" style="background:${SPECIES_COLOR[l.species] || '#0d4a43'}">${l.photo ? `<img src="${esc(l.photo)}" alt="" onerror="this.remove()">` : ic('i-paw', 'i pw')}</div>`;

  /* ---------- records (saved listings and shops) ---------- */
  function toListing(r){
    const type = r.listing_type;
    return {id: r.__backendId, name: r.title, breed: r.breed, species: r.species, age: r.age, gender: r.gender, type,
      price: Number(r.price) || 0, fee: type === 'mating' ? 'Fee on request' : undefined, seller: r.seller_id, area: r.area,
      vaccinated: !!r.vaccinated, photo: r.photo_url || '', details: r.details || '', status: r.status || 'live', rec: r};
  }
  function build(){
    const sellers = RECS.filter(r => r.record_type === 'seller');
    const listings = RECS.filter(r => r.record_type !== 'seller').sort((a, b) => String(b.created_at).localeCompare(String(a.created_at)));
    SELLERS = [...SAMPLE_SELLERS, ...sellers.map(r => ({id: r.seller_id, name: r.seller_name, type: r.shop_type, area: r.area,
      verified: !!r.verified, rating: 0, reviews: 0, years: 0, color: colorFor(r.seller_name), rec: r}))];
    LISTINGS = [...listings.map(toListing), ...SAMPLE_LISTINGS];
  }
  const dataHandler = { onDataChanged(rows){ RECS = rows || []; build(); rerender(); } };
  async function initData(){
    if (!window.dataSdk){ DB.local = true; build(); rerender(); return; }
    const r = await window.dataSdk.init(dataHandler);
    if (!r.isOk) toast('Could not load saved listings');
  }
  async function save(rec, isNew){
    if (DB.local){
      RECS = isNew
        ? [...RECS, {...rec, __backendId: 'local-' + Date.now() + '-' + Math.random().toString(36).slice(2, 6)}]
        : RECS.map(r => r.__backendId === rec.__backendId ? {...rec} : r);
      build(); rerender(); return true;
    }
    const r = isNew ? await window.dataSdk.create(rec) : await window.dataSdk.update(rec);
    return r.isOk;
  }
  async function remove(rec){
    if (DB.local){ RECS = RECS.filter(r => r.__backendId !== rec.__backendId); build(); rerender(); return true; }
    const r = await window.dataSdk.delete(rec);
    return r.isOk;
  }
  function rerender(){
    if (S.user && S.user.role === 'seller' && !me()){ S.user = null; toast('Your shop is no longer listed'); }
    renderSpChips(); renderSeg(); renderPets(); renderFeatured(); renderHomeSellers(); renderSellers();
    if (S.view === 'account') renderAccount();
  }

  /* ---------- navigation ---------- */
  function go(name){
    if (name === 'cart'){ openCart(); return; }
    if (name === S.view) return;
    const from = $('#v-' + S.view), to = $('#v-' + name);
    if (!to) return;
    from.classList.remove('on'); from.classList.add('leave');
    setTimeout(() => from.classList.remove('leave'), 260);
    to.classList.add('on');
    $$('#tabs .tab').forEach(t => t.classList.toggle('on', t.dataset.go === name));
    S.view = name;
    $('.screens').scrollTop = 0;
    to.scrollTop = 0;
    if (name === 'account') renderAccount();
    animateIn(to);
  }
  function animateIn(view){
    $$('.up', view).forEach(el => { el.style.animation = 'none'; void el.offsetWidth; el.style.animation = ''; });
    $$('[data-w]', view).forEach(b => { b.style.width = '0'; requestAnimationFrame(() => requestAnimationFrame(() => b.style.width = b.dataset.w + '%')); });
  }
  function toast(msg){
    $('#toastTxt').textContent = msg;
    const t = $('#toast'); t.classList.add('on');
    clearTimeout(toast._t); toast._t = setTimeout(() => t.classList.remove('on'), 2400);
  }
  function setBusy(btn, on){
    if (!btn) return;
    if (on){ btn.dataset.lbl = btn.textContent; btn.textContent = 'Saving…'; btn.disabled = true; }
    else { btn.textContent = btn.dataset.lbl || btn.textContent; btn.disabled = false; }
  }
  /* two taps for anything that deletes */
  function armed(t){
    if (t.dataset.armed) return true;
    t.dataset.armed = '1'; t.dataset.lbl = t.textContent; t.textContent = 'Tap again to confirm';
    setTimeout(() => { if (t.isConnected){ delete t.dataset.armed; t.textContent = t.dataset.lbl; } }, 3000);
    return false;
  }

  /* ---------- sheet ---------- */
  function openSheet(html){
    $('#sheetBody').innerHTML = html;
    $('#sheet').classList.add('on'); $('#scrim').classList.add('on');
  }
  function closeSheet(){ $('#sheet').classList.remove('on'); $('#scrim').classList.remove('on'); }
  $('#scrim').addEventListener('click', closeSheet);

  /* ---------- pets ---------- */
  function petCard(l){
    const s = sellerById(l.seller) || {name:'Seller', area:'Visakhapatnam'};
    const on = !!S.fav[l.id];
    return `<article class="lcard up" data-pet="${esc(l.id)}">
      <div class="im">${media(l)}<span class="tag">${TYPE[l.type]}</span>${s.verified ? `<span class="vb">${ic('i-shield')} Verified seller</span>` : ''}</div>
      <div class="bd">
        <div class="nm">
          <div><h3>${esc(l.name)}</h3><div class="meta">${esc(l.breed)} · ${esc(l.age)} · ${esc(l.gender)}</div></div>
          <button class="fav ${on ? 'on' : ''}" data-fav="${esc(l.id)}" aria-label="Save ${esc(l.name)}">${ic('i-heart')}</button>
        </div>
        <div class="loc">${ic('i-pin')} ${esc(l.area)} · ${esc(s.name)}</div>
        <div class="ft"><b>${priceTxt(l)}</b><span class="view-l">View details</span></div>
      </div>
    </article>`;
  }
  function renderSpChips(){
    $('#spChips').innerHTML = ['All', ...SPECIES].map(x => `<button class="chip ${x === S.petSp ? 'on' : ''}" data-sp="${x}">${x}</button>`).join('');
  }
  function renderSeg(){
    $$('#petSeg button').forEach(b => b.classList.toggle('on', b.dataset.t === S.petTab));
  }
  function renderPets(){
    const q = S.petQ.trim().toLowerCase();
    const list = LISTINGS.filter(l => visible(l) &&
      (S.petTab === 'all' || l.type === S.petTab) &&
      (S.petSp === 'All' || l.species === S.petSp) &&
      (!q || [l.name, l.breed, l.area, (sellerById(l.seller) || {}).name].join(' ').toLowerCase().includes(q)));
    $('#petList').innerHTML = list.map(petCard).join('') || `<div class="empty">No pets match. Try another breed, area or filter.</div>`;
  }
  function renderFeatured(){
    $('#featured').innerHTML = LISTINGS.filter(visible).slice(0, 5).map(l => `
      <div class="mini" data-pet="${esc(l.id)}" role="button">
        <div class="t" style="padding:0">${media(l)}</div>
        <div class="b"><b>${esc(l.name)}</b><span>${priceTxt(l)}</span></div>
      </div>`).join('') || `<div class="empty">New listings will appear here.</div>`;
  }
  function renderHomeSellers(){
    $('#homeSellers').innerHTML = SELLERS.map(s => `
      <div class="smini" data-seller="${esc(s.id)}" role="button">
        <div class="av" style="background:${s.color}">${initials(s.name)}</div>
        <b>${esc(s.name)}</b>
        <span>${esc(s.type)} · ${esc(s.area)}</span>
        <span>${s.rating ? '★ ' + s.rating + ' (' + s.reviews + ')' : 'New on Paw & Pal'}</span>
      </div>`).join('');
  }
  function renderSellers(){
    $('#sellerList').innerHTML = SELLERS.map(s => {
      const n = LISTINGS.filter(l => l.seller === s.id && visible(l)).length;
      return `<div class="seller up" data-seller="${esc(s.id)}" role="button">
        <div class="av" style="background:${s.color}">${initials(s.name)}</div>
        <div class="sb">
          <b>${esc(s.name)} ${s.verified ? '<span class="vtick">✓ Verified</span>' : ''}</b>
          <span>${esc(s.type)} · ${esc(s.area)}</span>
          <span>${s.rating ? '★ ' + s.rating + ' · ' + s.reviews + ' reviews' : 'New on Paw & Pal'} · ${n} listing${n === 1 ? '' : 's'}</span>
        </div>
        ${ic('i-arrow')}
      </div>`;
    }).join('');
  }

  function openPet(id){
    const l = LISTINGS.find(x => x.id === id); if (!l) return;
    const s = sellerById(l.seller) || {id:'', name:'Seller', area:'', type:'', color:'#0d4a43', rating:0, verified:false};
    const on = !!S.fav[id];
    const act = l.type === 'sale'
      ? `<button class="cta" data-act="reserve" data-id="${esc(id)}">Reserve with ₹500 deposit</button>`
      : l.type === 'adopt'
        ? `<button class="cta" data-act="adopt" data-id="${esc(id)}">Request to adopt</button>`
        : `<button class="cta" data-act="mate" data-id="${esc(id)}">Request a mating match</button>`;
    const manage = canManage(l) ? `<div class="btns-row">
        <button class="ghost-btn" data-edit="${esc(id)}">Edit listing</button>
        ${S.user.role === 'admin' ? `<button class="ghost-btn" data-hide="${esc(id)}">${l.status === 'hidden' ? 'Show to buyers' : 'Hide from buyers'}</button>` : ''}
      </div>` : '';
    openSheet(`
      <div class="big">${media(l)}</div>
      <div class="nm">
        <div><span class="eyebrow">${TYPE[l.type]} · ${esc(l.area)}</span><h3>${esc(l.name)}</h3></div>
        <button class="fav ${on ? 'on' : ''}" data-fav="${esc(id)}" aria-label="Save">${ic('i-heart')}</button>
      </div>
      ${l.status === 'hidden' ? '<div class="note" style="color:var(--coral-d);font-weight:600;margin-top:6px">Hidden from buyers</div>' : ''}
      <div class="pprice">${priceTxt(l)}</div>
      <div class="facts">
        <div><small>Breed</small><b>${esc(l.breed)}</b></div>
        <div><small>Age</small><b>${esc(l.age)}</b></div>
        <div><small>Gender</small><b>${esc(l.gender)}</b></div>
        <div><small>Vaccinated</small><b>${l.vaccinated ? 'Yes' : 'Not yet'}</b></div>
      </div>
      ${l.details ? `<p class="details">${esc(l.details)}</p>` : ''}
      <div class="seller" data-seller="${esc(s.id)}" role="button">
        <div class="av" style="background:${s.color}">${initials(s.name)}</div>
        <div class="sb">
          <b>${esc(s.name)} ${s.verified ? '<span class="vtick">✓ Verified</span>' : ''}</b>
          <span>${esc(s.type)} · ${esc(s.area)} · ${s.rating ? '★ ' + s.rating : 'New seller'}</span>
        </div>
        ${ic('i-arrow')}
      </div>
      ${act}
      <button class="ghost-btn" data-msg-seller="${esc(id)}">Message ${esc(s.name)}</button>
      ${manage}
      <div class="note" style="margin-top:12px">Demo: no payment or message is sent.</div>`);
  }
  function openSeller(id){
    const s = sellerById(id); if (!s) return;
    const list = LISTINGS.filter(l => l.seller === id && visible(l));
    openSheet(`
      <span class="eyebrow">${esc(s.type)} · ${esc(s.area)}</span>
      <h3>${esc(s.name)}</h3>
      <div class="note" style="margin-top:6px">${s.verified ? '✓ Verified seller · ' : ''}${list.length} listing${list.length === 1 ? '' : 's'}</div>
      ${list.map(petCard).join('') || '<div class="empty">No listings yet.</div>'}`);
  }

  /* ---------- pet form (seller and admin) ---------- */
  function openSell(){
    if (!S.user){ toast('Sign in as a seller to list a pet'); go('account'); return; }
    openPetForm();
  }
  function openPetForm(id){
    if (!S.user){ toast('Sign in as a seller to list a pet'); go('account'); return; }
    const l = id ? LISTINGS.find(x => x.id === id) : null;
    if (id && (!l || !canManage(l))){ toast('You can only edit your own listings'); return; }
    const realSellers = SELLERS.filter(s => s.rec);
    const v = l
      ? {title:l.name, species:l.species, breed:l.breed, age:l.age, gender:l.gender, listing_type:l.type, price:l.type === 'sale' ? l.price : '', area:l.area, photo:l.photo, details:l.details, seller:l.seller}
      : {title:'', species:'Dog', breed:'', age:'', gender:'Female', listing_type:'sale', price:'', area:AREAS[0], photo:'', details:'', seller: S.user.role === 'seller' ? S.user.id : (realSellers[0] || {}).id};
    const sellerField = S.user.role === 'admin'
      ? `<div class="field"><label for="pSeller">Seller</label><select id="pSeller">${SELLERS.map(s => `<option value="${esc(s.id)}" ${s.id === v.seller ? 'selected' : ''}>${esc(s.name)}</option>`).join('')}</select></div>`
      : '';
    openSheet(`
      <span class="eyebrow">${l ? 'Edit listing' : 'New listing'}</span>
      <h3>${l ? 'Edit pet' : 'Add a pet'}</h3>
      <div class="field"><label for="pTitle">Title</label><input id="pTitle" value="${esc(v.title)}" placeholder="e.g. Beagle puppy, female"></div>
      <div class="row2">
        <div class="field"><label for="pSp">Species</label><select id="pSp">${opts(SPECIES, v.species)}</select></div>
        <div class="field"><label for="pGender">Gender</label><select id="pGender">${opts(GENDERS, v.gender)}</select></div>
      </div>
      <div class="row2">
        <div class="field"><label for="pBreed">Breed</label><input id="pBreed" value="${esc(v.breed)}" placeholder="e.g. Beagle"></div>
        <div class="field"><label for="pAge">Age</label><input id="pAge" value="${esc(v.age)}" placeholder="e.g. 8 weeks"></div>
      </div>
      <div class="row2">
        <div class="field"><label for="pType">Listing type</label><select id="pType">${opts(LISTING_TYPES, v.listing_type)}</select></div>
        <div class="field"><label for="pPrice">Price in ₹ (for sale)</label><input id="pPrice" inputmode="numeric" value="${esc(v.price)}" placeholder="e.g. 12000"></div>
      </div>
      <div class="field"><label for="pArea">Area</label><select id="pArea">${opts(AREAS, v.area)}</select></div>
      ${sellerField}
      <div class="field"><label for="pPhoto">Photo link (web address of an image)</label><input id="pPhoto" value="${esc(v.photo)}" placeholder="https://…"></div>
      <div class="photo-prev" id="pPrev">${v.photo ? `<img src="${esc(v.photo)}" alt="" onerror="this.parentNode.textContent='That link did not load as an image'">` : 'Photo preview appears here'}</div>
      <div class="field"><label for="pDetails">Details</label><textarea id="pDetails" rows="4" placeholder="Vaccinations, temperament, parents, health checks…">${esc(v.details)}</textarea></div>
      <button class="cta" data-save-pet="${esc(id || '')}">${l ? 'Save changes' : 'Publish listing'}</button>`);
  }
  async function savePet(editId){
    const btn = document.querySelector('[data-save-pet]');
    const title = $('#pTitle').value.trim(), breed = $('#pBreed').value.trim();
    if (!title || !breed){ toast('Add a title and breed'); return; }
    const type = $('#pType').value;
    const price = Math.max(0, parseInt($('#pPrice').value.replace(/\D/g, ''), 10) || 0);
    if (type === 'sale' && !price){ toast('Add a price for a sale listing'); return; }
    const photo = $('#pPhoto').value.trim();
    if (photo && !/^https?:\/\//i.test(photo)){ toast('Photo link must start with https://'); return; }
    const existing = editId ? LISTINGS.find(x => x.id === editId) : null;
    if (existing && !canManage(existing)){ toast('You can only edit your own listings'); return; }
    const ownerId = existing ? existing.seller : (S.user.role === 'admin' ? $('#pSeller').value : S.user.id);
    if (!sellerById(ownerId)){ toast('Choose a seller'); return; }
    const base = existing ? existing.rec : {record_type:'listing', status:'live', vaccinated:false, seller_name:'', shop_type:'', verified:false, created_at:new Date().toISOString()};
    const rec = {...base, title, species:$('#pSp').value, breed, age:$('#pAge').value.trim() || 'Age not given', gender:$('#pGender').value,
      listing_type:type, price, area:$('#pArea').value, photo_url:photo, details:$('#pDetails').value.trim(), seller_id:ownerId};
    setBusy(btn, true);
    let ok = false;
    try { ok = await save(rec, !existing); } catch (e) { ok = false; }
    setBusy(btn, false);
    if (!ok){ toast('Could not save. Please try again'); return; }
    closeSheet();
    if (existing){ toast('Changes saved'); if (S.view === 'account') renderAccount(); return; }
    S.petTab = 'all'; S.petSp = 'All'; S.petQ = ''; $('#petQ').value = '';
    renderSpChips(); renderSeg(); renderPets();
    if (S.view !== 'account') go('pets'); else renderAccount();
    toast('Listed. It now shows in Pets');
  }
  async function toggleHide(id){
    const l = LISTINGS.find(x => x.id === id);
    if (!l || !canManage(l)) return;
    const next = l.status === 'hidden' ? 'live' : 'hidden';
    const ok = await save({...l.rec, status: next}, false);
    closeSheet();
    toast(ok ? (next === 'hidden' ? 'Hidden from buyers' : 'Live for buyers again') : 'Could not update. Try again');
  }
  async function deleteListing(id){
    const l = LISTINGS.find(x => x.id === id);
    if (!l || !canManage(l)) return;
    const ok = await remove(l.rec);
    toast(ok ? 'Listing deleted' : 'Could not delete. Try again');
    if (S.view === 'account') renderAccount();
  }
  async function toggleVerify(id){
    const s = sellerById(id);
    if (!s || !s.rec || S.user?.role !== 'admin') return;
    const ok = await save({...s.rec, verified: !s.verified}, false);
    toast(ok ? (s.verified ? 'Verification removed' : 'Shop marked as verified') : 'Could not update. Try again');
    if (S.view === 'account') renderAccount();
  }
  async function deleteSeller(id){
    const s = sellerById(id);
    if (!s || !s.rec || S.user?.role !== 'admin') return;
    let ok = true;
    for (const l of LISTINGS.filter(x => x.seller === id && x.rec)){ if (!(await remove(l.rec))) ok = false; }
    if (ok) ok = await remove(s.rec);
    toast(ok ? 'Shop and its listings deleted' : 'Some items could not be deleted');
    if (S.view === 'account') renderAccount();
  }

  /* ---------- sign in ---------- */
  async function sellerLogin(btn){
    const name = $('#aShop').value.trim();
    if (!name){ toast('Enter your shop name'); return; }
    const found = SELLERS.find(s => s.rec && s.name.toLowerCase() === name.toLowerCase());
    if (found){ S.user = {role:'seller', id:found.id}; toast(`Welcome back, ${found.name}`); renderAccount(); return; }
    const rec = {record_type:'seller', title:'', species:'', breed:'', age:'', gender:'', listing_type:'', price:0, area:$('#aArea').value,
      photo_url:'', details:'', status:'', vaccinated:false, seller_id:'sel-' + Date.now().toString(36) + Math.random().toString(36).slice(2, 6),
      seller_name:name, shop_type:$('#aShopType').value, verified:false, created_at:new Date().toISOString()};
    setBusy(btn, true);
    let ok = false;
    try { ok = await save(rec, true); } catch (e) { ok = false; }
    setBusy(btn, false);
    if (!ok){ toast('Could not create your shop. Try again'); return; }
    S.user = {role:'seller', id:rec.seller_id};
    toast(`Signed in as ${name}`);
    renderAccount();
  }
  function adminLogin(){
    const e = ($('#aAdmin').value || '').trim().toLowerCase();
    if (e !== ADMIN_EMAIL.toLowerCase()){ toast('That email is not an admin account'); return; }
    S.user = {role:'admin'}; S.admTab = 'listings';
    toast('Signed in as admin');
    renderAccount();
  }

  /* ---------- account view ---------- */
  const listRow = (l, actions) => `<div class="arow">${thumb(l)}<div class="ab">
      <b>${esc(l.name)}</b>
      <span>${esc(l.breed)} · ${priceTxt(l)}${l.status === 'hidden' ? ' · Hidden' : ''}${l.sample ? ' · Sample' : ''}</span>
      <span>${esc((sellerById(l.seller) || {}).name || '')}</span>
      ${actions.length ? `<div class="btns-row sm">${actions.map(([k, t, cls]) => `<button class="book ${cls || ''}" data-${k}="${esc(l.id)}">${t}</button>`).join('')}</div>` : ''}
    </div></div>`;
  function renderAccount(){
    const body = $('#acctBody');
    if (!S.user){
      body.innerHTML = `
        <div class="acct-card">
          <span class="eyebrow">For pet shops, breeders and shelters</span>
          <h3>Seller sign in</h3>
          <div class="note">Enter your shop name. The first time, we set up your shop.</div>
          <div class="field"><label for="aShop">Shop name</label><input id="aShop" placeholder="e.g. Vizag Pet Palace"></div>
          <div class="row2">
            <div class="field"><label for="aShopType">Shop type</label><select id="aShopType">${opts(SHOP_TYPES, 'Pet shop')}</select></div>
            <div class="field"><label for="aArea">Area</label><select id="aArea">${opts(AREAS, AREAS[0])}</select></div>
          </div>
          <button class="cta" data-seller-login="1">Continue as seller</button>
        </div>
        <div class="acct-card">
          <span class="eyebrow">Team access</span>
          <h3>Admin sign in</h3>
          <div class="note">Full access to every listing and shop.</div>
          <div class="field"><label for="aAdmin">Admin email</label><input id="aAdmin" type="email" placeholder="you@company.com"></div>
          <button class="ghost-btn" data-admin-login="1">Sign in as admin</button>
        </div>
        <div class="note" style="margin-top:14px">Demo sign-in: no password is asked for yet, so this is not secure enough for a live launch.</div>`;
      return;
    }
    if (S.user.role === 'admin'){
      const realListings = LISTINGS.filter(l => !l.sample);
      const realSellers = SELLERS.filter(s => s.rec);
      const live = realListings.filter(l => l.status !== 'hidden').length;
      const tab = S.admTab;
      const rows = tab === 'listings'
        ? LISTINGS.map(l => listRow(l, l.sample ? [] : [['edit', 'Edit'], ['hide', l.status === 'hidden' ? 'Show' : 'Hide'], ['dellist', 'Delete', 'danger']])).join('')
        : SELLERS.map(s => `<div class="arow"><div class="av" style="background:${s.color};width:64px;height:64px;font-size:18px;border-radius:14px">${initials(s.name)}</div><div class="ab">
            <b>${esc(s.name)} ${s.verified ? '<span class="vtick">✓ Verified</span>' : ''}</b>
            <span>${esc(s.type)} · ${esc(s.area)}${s.sample ? ' · Sample' : ''}</span>
            ${s.sample ? '' : `<div class="btns-row sm"><button class="book alt" data-verify="${esc(s.id)}">${s.verified ? 'Remove verified' : 'Mark verified'}</button><button class="book danger" data-delseller="${esc(s.id)}">Delete shop</button></div>`}
          </div></div>`).join('');
      body.innerHTML = `
        <div class="acct-card">
          <span class="eyebrow">Admin · full access</span>
          <h3>Everything in one place</h3>
          <div class="facts three" style="margin:10px 0 0">
            <div><small>Listings</small><b>${realListings.length}</b></div>
            <div><small>Live</small><b>${live}</b></div>
            <div><small>Shops</small><b>${realSellers.length}</b></div>
          </div>
          <div class="btns-row"><button class="cta" data-add-pet="1" style="margin-top:0">Add a listing</button><button class="ghost-btn" data-signout="1" style="margin-top:0">Sign out</button></div>
        </div>
        <div class="seg sm">
          <button class="${tab === 'listings' ? 'on' : ''}" data-adm="listings">Listings (${LISTINGS.length})</button>
          <button class="${tab === 'sellers' ? 'on' : ''}" data-adm="sellers">Shops (${SELLERS.length})</button>
        </div>
        ${rows || '<div class="empty">Nothing here yet.</div>'}`;
      return;
    }
    const s = me();
    if (!s){ S.user = null; renderAccount(); return; }
    const mine = LISTINGS.filter(l => l.rec && l.seller === s.id);
    body.innerHTML = `
      <div class="acct-card">
        <span class="eyebrow">Seller account</span>
        <h3>${esc(s.name)}</h3>
        <div class="note">${esc(s.type)} · ${esc(s.area)} · ${s.verified ? '✓ Verified' : 'Verification pending'}</div>
        <div class="btns-row"><button class="cta" data-add-pet="1" style="margin-top:0">Add a pet</button><button class="ghost-btn" data-signout="1" style="margin-top:0">Sign out</button></div>
      </div>
      <div class="sec-t"><h2>My listings</h2><span class="note">${mine.length}</span></div>
      ${mine.map(l => listRow(l, [['edit', 'Edit'], ['hide', l.status === 'hidden' ? 'Show' : 'Hide'], ['dellist', 'Delete', 'danger']])).join('') || '<div class="empty">No listings yet. Tap Add a pet to start.</div>'}`;
  }

  /* ---------- cart + shop ---------- */
  function openCart(){
    const ids = PRODUCTS.filter(p => S.cart[p.id] > 0);
    const body = ids.length ? ids.map(p => `
      <div class="ci">
        <div class="t" style="background:${p.color}1f;color:${p.color}">${ic(p.icon)}</div>
        <div><b>${p.name}</b><span class="note">${rupee(priceOf(p))}${S.sub && p.sub ? ' · subscribed' : ''}</span>
          <div class="qty"><button data-dec="${p.id}" aria-label="Less">${ic('i-minus')}</button><b>${S.cart[p.id]}</b><button data-inc="${p.id}" aria-label="More">${ic('i-plus')}</button></div></div>
        <b>${rupee(priceOf(p) * S.cart[p.id])}</b>
      </div>`).join('')
      : `<div class="empty">Your cart is empty.<br>Add something your pet will love.</div>`;
    openSheet(`
      <span class="eyebrow">Your cart</span>
      <h3>Checkout</h3>
      <div style="margin-top:6px">${body}</div>
      ${ids.length ? `<div class="tot"><span>Total</span><span>${rupee(total())}</span></div>
      <div class="note">${total() >= 499 ? 'Free delivery applied.' : 'Add ' + rupee(499 - total()) + ' more for free delivery.'} UPI, card or cash on delivery.</div>
      <button class="cta" id="pay">Place order</button>` : ''}`);
  }
  function renderShopChips(){
    const cats = ['All','Food','Treats','Litter','Toys','Beds','Health'];
    $('#shopChips').innerHTML = cats.map(c => `<button class="chip ${c === S.shopCat ? 'on' : ''}" data-cat="${c}">${c}</button>`).join('');
  }
  function renderShop(){
    const q = S.shopQ.trim().toLowerCase();
    const list = PRODUCTS.filter(p => (S.shopCat === 'All' || p.cat === S.shopCat) && (!q || p.name.toLowerCase().includes(q)));
    $('#shopList').innerHTML = list.map(p => {
      const inC = S.cart[p.id];
      return `<div class="row">
        <div class="t" style="background:${p.color}1f;color:${p.color}">${ic(p.icon)}</div>
        <div><b>${p.name}</b><small>${p.cat}</small>${S.sub && p.sub ? '<span class="sub-tag">Save 10%</span>' : ''}
          <span class="pr">${rupee(priceOf(p))} ${S.sub && p.sub ? `<s style="font-size:13px;color:#8aa39c;font-weight:500">${rupee(p.price)}</s>` : ''}</span></div>
        <button class="add-b ${inC ? 'done' : ''}" data-add="${p.id}" aria-label="Add ${p.name}">${ic(inC ? 'i-check' : 'i-plus')}</button>
      </div>`;
    }).join('') || `<div class="empty">No products match.</div>`;
  }
  function renderCare(){
    $('#svcList').innerHTML = SERVICES.map((s, i) => `
      <div class="svc up" style="animation-delay:${i * .06}s">
        <div class="ic" style="background:${s.bg};color:${s.fg}">${ic(s.icon)}</div>
        <div><b>${s.name}</b><p>${s.desc}</p>
          <div class="fr"><span><small>From</small>${s.from}</span><button class="book" data-book="${s.name}">Book</button></div>
        </div>
      </div>`).join('');
  }
  function openBook(name){
    S.slot = null;
    openSheet(`
      <span class="eyebrow">Book a service</span>
      <h3>${name}</h3>
      <div class="sl">Pick a time today or tomorrow</div>
      <div class="slots">${SLOTS.map(s => `<button class="slot" data-slot="${s}">${s}</button>`).join('')}</div>
      <div class="sl">For</div>
      <div class="note" style="font-size:15px;color:var(--ink);font-weight:600">Bruno · Madhurawada</div>
      <button class="cta" id="confirmBook">Confirm booking</button>`);
  }
  function renderCartBar(){
    const n = count(), bar = $('#cartBar'), badge = $('#cartN');
    bar.classList.toggle('on', n > 0);
    $('#cbN').textContent = n + (n === 1 ? ' item' : ' items');
    $('#cbT').textContent = '· ' + rupee(total());
    badge.style.display = n ? 'grid' : 'none';
    badge.textContent = n;
    badge.classList.remove('bump'); void badge.offsetWidth; badge.classList.add('bump');
  }
  function fly(from){
    const phone = $('#phone').getBoundingClientRect();
    const a = from.getBoundingClientRect();
    const b = $('#tabs .tab[data-go="shop"]').getBoundingClientRect();
    const sx = a.left - phone.left + a.width/2 - 8, sy = a.top - phone.top + a.height/2 - 8;
    const ex = b.left - phone.left + b.width/2 - 8, ey = b.top - phone.top + 10;
    const dot = document.createElement('div');
    dot.className = 'fly'; $('#phone').appendChild(dot);
    dot.animate([
      {transform:`translate(${sx}px,${sy}px) scale(1)`, opacity:1},
      {transform:`translate(${(sx+ex)/2}px,${Math.min(sy,ey)-80}px) scale(1.2)`, opacity:1, offset:.5},
      {transform:`translate(${ex}px,${ey}px) scale(.4)`, opacity:.5}
    ], {duration:700, easing:'cubic-bezier(.5,0,.3,1)'}).onfinish = () => dot.remove();
  }

  /* ---------- events ---------- */
  document.addEventListener('click', e => {
    const t = e.target.closest('button, [data-pet], [data-seller], [data-go], [data-filter], [data-breed]');
    if (!t) return;
    const d = t.dataset;

    if (d.go){ e.preventDefault(); closeSheet(); go(d.go); if (d.focus) setTimeout(() => $('#petQ').focus(), 500); return; }
    if (d.account){ go('account'); return; }
    if (d.filter){ closeSheet(); S.petTab = d.filter; S.petSp = 'All'; S.petQ = ''; $('#petQ').value = ''; renderSpChips(); renderSeg(); renderPets(); go('pets'); return; }
    if (d.breed){ closeSheet(); S.petTab = 'all'; S.petSp = 'All'; S.petQ = d.breed; $('#petQ').value = d.breed; renderSpChips(); renderSeg(); renderPets(); go('pets'); return; }
    if (d.sell){ openSell(); return; }
    if (d.sellerLogin !== undefined){ sellerLogin(t); return; }
    if (d.adminLogin !== undefined){ adminLogin(); return; }
    if (d.signout !== undefined){ S.user = null; toast('Signed out'); renderAccount(); return; }
    if (d.addPet !== undefined){ openPetForm(); return; }
    if (d.savePet !== undefined){ savePet(d.savePet || ''); return; }
    if (d.edit){ openPetForm(d.edit); return; }
    if (d.hide){ toggleHide(d.hide); return; }
    if (d.dellist){ if (!armed(t)) return; deleteListing(d.dellist); return; }
    if (d.verify){ toggleVerify(d.verify); return; }
    if (d.delseller){ if (!armed(t)) return; deleteSeller(d.delseller); return; }
    if (d.adm){ S.admTab = d.adm; renderAccount(); return; }
    if (d.fav){
      const id = d.fav; S.fav[id] = !S.fav[id];
      t.classList.toggle('on', !!S.fav[id]);
      renderPets();
      toast(S.fav[id] ? 'Saved' : 'Removed from saved');
      return;
    }
    if (d.act){
      const l = LISTINGS.find(x => x.id === d.id);
      if (!l) return;
      const s = sellerById(l.seller); const who = s ? s.name : 'the seller';
      if (d.act === 'reserve') toast(`Reserved ${l.name}. ₹500 deposit (demo)`);
      else if (d.act === 'adopt') toast(`Adoption request sent to ${who} (demo)`);
      else toast(`Mating request sent to ${who} (demo)`);
      return;
    }
    if (d.msgSeller){ const l = LISTINGS.find(x => x.id === d.msgSeller); const s = l && sellerById(l.seller); toast(`Message sent to ${s ? s.name : 'seller'} (demo)`); return; }
    if (d.seller){ openSeller(d.seller); return; }
    if (d.pet){ openPet(d.pet); return; }
    if (d.sp){ S.petSp = d.sp; renderSpChips(); renderPets(); return; }
    if (d.t){ S.petTab = d.t; renderSeg(); renderPets(); return; }
    if (d.cat){ S.shopCat = d.cat; renderShopChips(); renderShop(); return; }
    if (d.add){
      const id = +d.add;
      S.cart[id] = (S.cart[id] || 0) + 1;
      fly(t);
      const p = PRODUCTS.find(x => x.id === id);
      setTimeout(() => { renderShop(); renderCartBar(); }, 360);
      toast(p.name.split(',')[0] + ' added to cart');
      return;
    }
    if (d.inc){ S.cart[d.inc]++; renderShop(); renderCartBar(); openCart(); return; }
    if (d.dec){ const k = d.dec; S.cart[k]--; if (S.cart[k] <= 0) delete S.cart[k]; renderShop(); renderCartBar(); openCart(); return; }
    if (d.book){ openBook(d.book); return; }
    if (d.slot){ S.slot = d.slot; $$('.slot').forEach(b => b.classList.toggle('on', b === t)); return; }
    if (d.hero){
      $$('.pet-chip').forEach(b => b.classList.toggle('on', b === t));
      if (d.hero === 'milo'){
        $('#heroH').textContent = "Milo's next check-up is in 3 weeks";
        $('#heroP').textContent = 'Track his weight and records in the health card.';
      } else if (d.hero === 'bruno'){
        $('#heroH').textContent = "Bruno's rabies booster is in 12 days";
        $('#heroP').textContent = 'Book a home visit near Madhurawada.';
      } else { toast('Pet profile setup starts here (demo)'); }
      return;
    }
    if (t.id === 'pay'){ closeSheet(); toast('Demo only: your order would be placed now'); return; }
    if (t.id === 'cbGo'){ openCart(); return; }
    if (t.id === 'confirmBook'){
      if (!S.slot){ toast('Pick a time slot first'); return; }
      closeSheet(); toast('Booked for ' + S.slot + '. We will confirm on WhatsApp');
      return;
    }
  });

  document.addEventListener('input', e => {
    if (e.target.id === 'pPhoto'){
      const v = e.target.value.trim();
      $('#pPrev').innerHTML = /^https?:\/\//i.test(v)
        ? `<img src="${esc(v)}" alt="" onerror="this.parentNode.textContent='That link did not load as an image'">`
        : 'Photo preview appears here';
    }
  });
  $('#petQ').addEventListener('input', e => { S.petQ = e.target.value; renderPets(); });
  $('#shopQ').addEventListener('input', e => { S.shopQ = e.target.value; renderShop(); });
  $('#subT').addEventListener('change', e => { S.sub = e.target.checked; renderShop(); renderCartBar(); toast(S.sub ? 'Subscribe and save 10% on food and litter' : 'Subscription off'); });

  /* ---------- init ---------- */
  build(); rerender();
  renderShopChips(); renderShop(); renderCare(); renderCartBar();
  initData();
  animateIn($('#v-home'));
})();