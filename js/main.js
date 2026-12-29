(() => {
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const rupee = n => '₹' + n.toLocaleString('en-IN');
  const icon = (id, cls = 'i') => `<svg class="${cls}"><use href="#${id}"/></svg>`;

  /* ---------- data ---------- */
  const CATS = ['All','Food','Treats','Litter','Toys','Beds','Grooming','Health'];
  const PRODUCTS = [
    {id:1, name:'Chicken & Rice Adult Dog Food 3kg', cat:'Food', icon:'i-sack', color:'#2f8f74', price:1249, sub:true, rating:'4.7', tag:'Bestseller'},
    {id:2, name:'Puppy Starter Kibble 1.5kg', cat:'Food', icon:'i-sack', color:'#ff8a6b', price:899, sub:true, rating:'4.8', tag:'New'},
    {id:3, name:'Clumping Cat Litter 5L', cat:'Litter', icon:'i-drop', color:'#7aa7e0', price:549, sub:true, rating:'4.6', tag:''},
    {id:4, name:'Dental Chew Sticks 200g', cat:'Treats', icon:'i-bone', color:'#ffc53d', price:349, sub:false, rating:'4.5', tag:''},
    {id:5, name:'Rope and Ball Play Set', cat:'Toys', icon:'i-ball', color:'#e26f9a', price:399, sub:false, rating:'4.4', tag:''},
    {id:6, name:'Orthopaedic Dog Bed, Medium', cat:'Beds', icon:'i-bed', color:'#6c5ce7', price:1899, sub:false, rating:'4.9', tag:'Top rated'},
    {id:7, name:'Gentle Oatmeal Shampoo 250ml', cat:'Grooming', icon:'i-drop', color:'#3fb8a0', price:299, sub:false, rating:'4.6', tag:''},
    {id:8, name:'Joint Care Supplement, 60 chews', cat:'Health', icon:'i-plus-c', color:'#0d4a43', price:799, sub:true, rating:'4.7', tag:''}
  ];
  const PETS = ['All','Dogs','Cats','Birds'];
  const LISTINGS = [
    {id:'l1', pet:'Dogs', title:'Labrador puppies, vaccinated', type:'sale', price:'₹18,000', area:'Madhurawada', seller:'Sri Lakshmi Pet House', breeder:true, img:'https://images.pexels.com/photos/7788603/pexels-photo-7788603.jpeg', alt:'Labrador puppy sitting on the floor'},
    {id:'l2', pet:'Cats', title:'Rescue kitten needs a home', type:'adopt', price:'Free', area:'Gajuwaka', seller:'Rushikonda Rescue Trust', breeder:false, img:'https://images.pexels.com/photos/7193186/pexels-photo-7193186.jpeg', alt:'Kitten with bright eyes'},
    {id:'l3', pet:'Cats', title:'Calico cat, mating match', type:'mating', price:'Fee on request', area:'MVP Colony', seller:'Happy Tails Breeders', breeder:true, img:'https://images.pexels.com/photos/19834943/pexels-photo-19834943.jpeg', alt:'Calico cat looking at the camera'},
    {id:'l4', pet:'Dogs', title:'Toy poodle puppy, 3 months', type:'sale', price:'₹28,000', area:'Siripuram', seller:'Sri Lakshmi Pet House', breeder:true, img:'https://images.pexels.com/photos/9191500/pexels-photo-9191500.jpeg', alt:'Poodle puppy on a cushion'},
    {id:'l5', pet:'Dogs', title:'Chihuahua puppy, rehomed', type:'adopt', price:'Free', area:'Rushikonda', seller:'Rushikonda Rescue Trust', breeder:false, img:'https://images.pexels.com/photos/20321657/pexels-photo-20321657.jpeg', alt:'Chihuahua puppy on a pink blanket'},
    {id:'l6', pet:'Dogs', title:'Golden retriever puppy, 8 weeks', type:'sale', price:'₹32,000', area:'MVP Colony', seller:'Happy Tails Breeders', breeder:true, img:'https://images.pexels.com/photos/33381891/pexels-photo-33381891.jpeg', alt:'Golden retriever puppy sitting in grass'},
    {id:'l7', pet:'Cats', title:'Tabby kitten, litter trained', type:'adopt', price:'Free', area:'Seethammadhara', seller:'Rushikonda Rescue Trust', breeder:false, img:'https://images.pexels.com/photos/16975676/pexels-photo-16975676.jpeg', alt:'Tabby kitten lying on the floor'},
    {id:'l8', pet:'Birds', title:'Green parrot, hand-reared', type:'sale', price:'₹4,500', area:'Siripuram', seller:'Feather Nest Aviary', breeder:true, img:'https://images.pexels.com/photos/34972912/pexels-photo-34972912.jpeg', alt:'Two green parrots perched on a wooden bar'}
  ];
  const SELLERS = [
    {name:'Sri Lakshmi Pet House', kind:'Pet shop', area:'Madhurawada', rating:'4.8', bg:'#d7f1e6', fg:'#0d4a43'},
    {name:'Happy Tails Breeders', kind:'Dog and cat breeder', area:'MVP Colony', rating:'4.9', bg:'#ffe3d9', fg:'#b8421f'},
    {name:'Feather Nest Aviary', kind:'Bird breeder', area:'Siripuram', rating:'4.7', bg:'#d6eafc', fg:'#1d4f80'},
    {name:'Rushikonda Rescue Trust', kind:'Animal shelter', area:'Rushikonda', rating:'4.9', bg:'#fff1c2', fg:'#7a5300'}
  ];
  const SERVICES = [
    {name:'Vet visit', desc:'Clinic or home visit, with vaccine reminders.', from:'₹399', icon:'i-syringe', bg:'#d7f1e6', fg:'#0d4a43'},
    {name:'Groomer', desc:'Bath, trim and nail care from verified groomers.', from:'₹499', icon:'i-scissor', bg:'#ffe3d9', fg:'#b8421f', photo:'https://images.pexels.com/photos/19145894/pexels-photo-19145894.jpeg'},
    {name:'Boarding and daycare', desc:'Safe stays for travel and festival weeks.', from:'₹699/day', icon:'i-house', bg:'#d6eafc', fg:'#1d4f80'},
    {name:'Pet taxi', desc:'Comfortable rides to the vet or across the city.', from:'₹249/ride', icon:'i-car', bg:'#fff1c2', fg:'#7a5300'}
  ];

  /* ---------- state ---------- */
  let cart = {};              // id -> qty
  let subOn = false;
  let cat = 'All';
  let tab = 'all';

  const priceOf = p => subOn && p.sub ? Math.round(p.price * 0.9) : p.price;

  /* ---------- shop ---------- */
  function renderChips(){
    $('#chips').innerHTML = CATS.map(c => `<button class="chip ${c===cat?'on':''}" data-cat="${c}">${c}</button>`).join('');
  }
  function renderProducts(){
    const list = PRODUCTS.filter(p => cat === 'All' || p.cat === cat);
    $('#productGrid').innerHTML = list.map(p => {
      const inCart = cart[p.id];
      const now = priceOf(p);
      return `<article class="card reveal in">
        <div class="p-tile" style="background:${p.color}1f;color:${p.color}">
          ${p.tag ? `<span class="tag">${p.tag}</span>` : ''}
          <svg viewBox="0 0 24 24"><use href="#${p.icon}"/></svg>
        </div>
        <div class="p-body">
          <span class="p-meta">${p.cat} · ★ ${p.rating}</span>
          <h3>${p.name}</h3>
          <div class="price"><b>${rupee(now)}</b>${subOn && p.sub ? `<s>${rupee(p.price)}</s><span class="sub">Subscribe</span>` : ''}</div>
          <button class="add ${inCart?'done':''}" data-add="${p.id}">${inCart ? icon('i-check') + ' Added' : icon('i-plus') + ' Add to cart'}</button>
        </div>
      </article>`;
    }).join('') || `<div class="empty">Nothing in this category yet.</div>`;
  }

  /* ---------- listings ---------- */
  const TYPE_LABEL = {sale:'For sale', adopt:'Adopt', mating:'Mating'};
  const BUY_LABEL = {sale:'Reserve', adopt:'Request to adopt', mating:'Ask about match'};
  let pet = 'All';
  function renderPets(){
    $('#breeds').innerHTML = PETS.map(p => `<button class="chip ${p===pet?'on':''}" data-pet="${p}">${p}</button>`).join('');
  }
  function renderSellers(){
    $('#sellerGrid').innerHTML = SELLERS.map(s => {
      const n = LISTINGS.filter(l => l.seller === s.name).length;
      return `<article class="card reveal in" style="padding:24px;gap:14px">
        <div style="display:flex;gap:14px;align-items:center">
          <span style="width:52px;height:52px;border-radius:50%;background:${s.bg};color:${s.fg};display:grid;place-items:center;font-family:var(--display);font-weight:800;font-size:22px;flex:none">${s.name[0]}</span>
          <div><h3 style="font-size:19px">${s.name}</h3><span class="p-meta">${s.kind}</span></div>
        </div>
        <p style="color:var(--muted);font-size:15px">${icon('i-pin')} ${s.area}, Visakhapatnam</p>
        <p style="font-size:15px"><b>${s.rating}</b> rating · ${n} listings · ${icon('i-shield')} Verified</p>
        <button class="btn btn-line" data-seller="${s.name}" style="margin-top:auto">See their pets</button>
      </article>`;
    }).join('');
  }
  function renderListings(){
    const q = $('#q').value.trim().toLowerCase();
    const list = LISTINGS.filter(l => (tab === 'all' || l.type === tab) && (pet === 'All' || l.pet === pet) && (!q || (l.title + ' ' + l.area + ' ' + l.seller).toLowerCase().includes(q)));
    $('#listGrid').innerHTML = list.map(l => `
      <article class="card reveal in">
        <div class="l-img"><img src="${l.img}" alt="${l.alt}">
          <span class="l-badge">${l.breeder ? icon('i-shield') + 'Verified' : 'Shelter'}</span>
        </div>
        <div class="l-body">
          <span class="p-meta">${TYPE_LABEL[l.type]}</span>
          <h3>${l.title}</h3>
          <span class="l-loc">${icon('i-pin')} ${l.area}, Visakhapatnam</span>
          <span class="l-loc">Sold by ${l.seller}</span>
          <div class="l-foot"><b>${l.price}</b></div>
        </div>
        <div class="l-actions">
          <button class="wa" data-wa="${l.id}">${icon('i-chat')} WhatsApp</button>
          <button class="msg" data-buy="${l.id}">${BUY_LABEL[l.type]}</button>
        </div>
      </article>`).join('') || `<div class="empty" style="grid-column:1/-1">No listings match. Try another breed, area or seller.</div>`;
  }

  /* ---------- services ---------- */
  function renderServices(){
    $('#svcGrid').innerHTML = SERVICES.map((s,i) => `
      <article class="card svc reveal in" style="animation-delay:${i*0.05}s">
        ${s.photo ? `<div class="svc-photo"><img src="${s.photo}" alt="A dog being groomed"></div>` : `<div class="svc-ic" style="background:${s.bg};color:${s.fg}">${icon(s.icon)}</div>`}
        <h3>${s.name}</h3>
        <p>${s.desc}</p>
        <div class="price" style="padding-top:0"><span class="p-meta">From</span><b>${s.from}</b></div>
        <button class="btn btn-dark btn-sm" data-book="${s.name}">Book now</button>
      </article>`).join('');
  }

  /* ---------- cart ---------- */
  function cartCount(){ return Object.values(cart).reduce((a,b)=>a+b,0); }
  function renderCart(){
    const ids = Object.keys(cart).filter(id => cart[id] > 0);
    let total = 0;
    $('#cartList').innerHTML = ids.length ? ids.map(id => {
      const p = PRODUCTS.find(x => x.id == id);
      const line = priceOf(p) * cart[id];
      total += line;
      return `<div class="ci">
        <div class="sw" style="background:${p.color}"><svg viewBox="0 0 24 24"><use href="#${p.icon}"/></svg></div>
        <div><strong>${p.name}</strong><span>${rupee(priceOf(p))}${subOn && p.sub ? ' · subscribed' : ''}</span>
          <div class="qty"><button data-dec="${id}" aria-label="Less">${icon('i-minus')}</button><b>${cart[id]}</b><button data-inc="${id}" aria-label="More">${icon('i-plus')}</button></div>
        </div>
        <b>${rupee(line)}</b>
      </div>`;
    }).join('') : `<div class="dr-empty">${icon('i-cart')}<p>Your cart is empty.<br>Add something your pet will love.</p></div>`;
    $('#subtotal').textContent = rupee(total);
    $('#cartNote').textContent = total >= 499 ? 'Free delivery applied. Pay by UPI, card or cash on delivery.' : `Add ${rupee(499 - total)} more for free delivery.`;
    const c = cartCount();
    const badge = $('#cartCount');
    badge.textContent = c;
    badge.classList.remove('bump'); void badge.offsetWidth; badge.classList.add('bump');
  }
  function openCart(on){ $('#drawer').classList.toggle('on', on); $('#overlay').classList.toggle('on', on); }

  function flyTo(fromEl){
    const from = fromEl.getBoundingClientRect();
    const to = $('#cartOpen').getBoundingClientRect();
    const dot = document.createElement('div');
    dot.className = 'fly';
    document.body.appendChild(dot);
    const sx = from.left + from.width/2 - 9, sy = from.top + from.height/2 - 9;
    const ex = to.left + to.width/2 - 9, ey = to.top + to.height/2 - 9;
    const anim = dot.animate([
      {transform:`translate(${sx}px,${sy}px) scale(1)`, opacity:1},
      {transform:`translate(${(sx+ex)/2}px,${Math.min(sy,ey)-90}px) scale(1.2)`, opacity:1, offset:.5},
      {transform:`translate(${ex}px,${ey}px) scale(.4)`, opacity:.6}
    ], {duration:760, easing:'cubic-bezier(.5,0,.3,1)'});
    anim.onfinish = () => dot.remove();
  }

  function toast(msg){
    $('#toastText').textContent = msg;
    const t = $('#toast');
    t.classList.add('on');
    clearTimeout(toast._t);
    toast._t = setTimeout(() => t.classList.remove('on'), 2600);
  }

  /* ---------- events ---------- */
  document.addEventListener('click', e => {
    const t = e.target.closest('button, a');
    if (!t) return;

    if (t.dataset.cat) { cat = t.dataset.cat; renderChips(); renderProducts(); return; }
    if (t.dataset.add) {
      const id = t.dataset.add;
      cart[id] = (cart[id] || 0) + 1;
      const p = PRODUCTS.find(x => x.id == id);
      flyTo(t);
      setTimeout(() => { renderCart(); renderProducts(); }, 380);
      toast(`${p.name} added to cart`);
      return;
    }
    if (t.dataset.inc) { cart[t.dataset.inc]++; renderCart(); renderProducts(); return; }
    if (t.dataset.dec) { cart[t.dataset.dec]--; if (cart[t.dataset.dec] <= 0) delete cart[t.dataset.dec]; renderCart(); renderProducts(); return; }
    if (t.dataset.tab) {
      tab = t.dataset.tab;
      $$('#segs button').forEach(b => b.classList.toggle('on', b === t));
      renderListings(); return;
    }
    if (t.dataset.pet) { pet = t.dataset.pet; renderPets(); renderListings(); return; }
    if (t.dataset.seller) {
      $('#q').value = t.dataset.seller; tab = 'all'; pet = 'All';
      $$('#segs button').forEach(b => b.classList.toggle('on', b.dataset.tab === 'all'));
      renderPets(); renderListings(); $('#buy').scrollIntoView({behavior:'smooth'}); return;
    }
    if (t.dataset.buy) {
      const l = LISTINGS.find(x => x.id === t.dataset.buy);
      toast(l.type === 'adopt' ? `Adoption request sent to ${l.seller} (demo)` : `Reserved for 24 hours with ${l.seller} (demo)`);
      return;
    }
    if (t.dataset.wa) { toast('Opening WhatsApp to chat with the seller (demo)'); return; }
    if (t.dataset.msg) { toast('Message sent. The seller replies in the app (demo)'); return; }
    if (t.dataset.book) {
      $('#bookTitle').textContent = t.dataset.book;
      $('#bookDlg').showModal();
      return;
    }
    if (t.dataset.lang) return;
  });

  $('#q').addEventListener('input', renderListings);
  $('#subToggle').addEventListener('change', e => { subOn = e.target.checked; renderProducts(); renderCart(); toast(subOn ? 'Subscribe and save: 10% off food and litter' : 'Subscription pricing off'); });
  $('#cartOpen').addEventListener('click', () => openCart(true));
  $('#cartClose').addEventListener('click', () => openCart(false));
  $('#overlay').addEventListener('click', () => openCart(false));
  $('#checkout').addEventListener('click', () => {
    if (!cartCount()) { toast('Add something to your cart first'); return; }
    toast('Checkout is a demo here. Your order would be placed now');
  });
  $('#bookCancel').addEventListener('click', () => $('#bookDlg').close());
  $('#bookForm').addEventListener('submit', e => { e.preventDefault(); $('#bookDlg').close(); toast('Request sent. We will confirm on WhatsApp (demo)'); });
  $('#seenBtn').addEventListener('click', e => { e.target.textContent = 'Thanks, owner notified'; e.target.style.background = '#2f8f74'; e.target.style.color = '#fff'; toast('Owner has been told you spotted Milo'); });
  $('#joinBtn').addEventListener('click', e => { e.preventDefault(); toast('Membership starts after checkout (demo)'); });
  $('#newsForm').addEventListener('submit', e => { e.preventDefault(); toast('You are on the list for offers'); e.target.reset(); });

  // language switch
  $$('.lang button').forEach(b => b.addEventListener('click', () => {
    const lang = b.dataset.lang;
    $$('.lang button').forEach(x => x.classList.toggle('on', x === b));
    document.documentElement.lang = lang;
    $$('[data-en]').forEach(el => { el.textContent = el.dataset[lang === 'te' ? 'te' : 'en'] || el.dataset.en; });
    $$('[data-en-html]').forEach(el => { el.innerHTML = el.dataset[lang === 'te' ? 'teHtml' : 'enHtml']; });
  }));

  /* ---------- reveal + progress ---------- */
  const io = new IntersectionObserver(entries => {
    entries.forEach(en => {
      if (!en.isIntersecting) return;
      en.target.classList.add('in');
      $$('.bar i', en.target).forEach(b => b.style.width = b.dataset.w + '%');
      io.unobserve(en.target);
    });
  }, {threshold:.15});
  const watch = () => $$('.reveal:not(.in), .vac').forEach(el => io.observe(el));

  /* ---------- init ---------- */
  renderChips(); renderProducts(); renderPets(); renderSellers(); renderListings(); renderServices(); renderCart();
  $$('[data-te-html]').forEach(el => el.dataset.teHtml = el.dataset.teHtml || '');
  watch();
  // Services and listings are rendered after the observer exists, so mark them as seen
  document.addEventListener('DOMContentLoaded', watch);
})();