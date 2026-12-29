import Head from "next/head";
import type { ReactNode } from "react";
import { useEffect, useMemo, useState } from "react";
import type { Catalog, Product } from "../lib/marketplace";

const services = [
  ["Vet visit", "Clinic or home visit, with vaccine reminders.", "₹399", "i-syringe", "#d7f1e6", "#0d4a43"],
  ["Groomer", "Bath, trim and nail care from verified groomers.", "₹499", "i-scissor", "#ffe3d9", "#b8421f"],
  ["Boarding and daycare", "Safe stays for travel and festival weeks.", "₹699/day", "i-house", "#d6eafc", "#1d4f80"],
  ["Pet taxi", "Comfortable rides to the vet or across the city.", "₹249/ride", "i-car", "#fff1c2", "#7a5300"],
];
const categories = ["All", "Food", "Treats", "Litter", "Toys", "Beds", "Grooming", "Health"];

function Icon({ name, className = "i" }: { name: string; className?: string }) {
  return <svg className={className} aria-hidden="true"><use href={`#${name}`} /></svg>;
}

function IconSprite() {
  const paths: Record<string, ReactNode> = {
    "i-paw": <><ellipse cx="12" cy="15.5" rx="5.2" ry="4.3" /><circle cx="5.3" cy="10.2" r="2.2" /><circle cx="9.3" cy="6" r="2.3" /><circle cx="14.7" cy="6" r="2.3" /><circle cx="18.7" cy="10.2" r="2.2" /></>,
    "i-bone": <path d="M7 4.5a2.5 2.5 0 0 0-3.5 3.5L4.7 9.1 14.9 19.3l1.2-1.2-.6-.6a2.5 2.5 0 0 0 3.5-3.5 2.5 2.5 0 0 0-3.5-3.5l-.6-.6z" />,
    "i-drop": <path d="M12 2.5s6.5 7 6.5 12a6.5 6.5 0 0 1-13 0c0-5 6.5-12 6.5-12z" />,
    "i-sack": <path d="M9 3h6l1 3c2.6 1.5 4 4 4 7.5C20 18 17 21 12 21s-8-3-8-7.5C4 10 5.4 7.5 8 6z" />,
    "i-ball": <circle cx="12" cy="12" r="9" />,
    "i-bed": <><rect x="2" y="12" width="20" height="6" rx="2" /><path d="M4 12V7a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v5z" /></>,
    "i-cart": <><path d="M3 4h2l2.2 10.2a1 1 0 0 0 1 .8h8.6a1 1 0 0 0 1-.8L20 8H6.2" /><circle cx="9.5" cy="19.5" r="1.4" /><circle cx="17" cy="19.5" r="1.4" /></>,
    "i-search": <><circle cx="11" cy="11" r="6.8" /><path d="M20 20l-4.3-4.3" /></>,
    "i-pin": <><path d="M12 21s-6.5-5.6-6.5-11.2a6.5 6.5 0 0 1 13 0C18.5 15.4 12 21 12 21z" /><circle cx="12" cy="9.8" r="2.3" /></>,
    "i-check": <path d="M5 12.5l4.5 4.5L19 7.5" />,
    "i-plus": <path d="M12 5v14M5 12h14" />,
    "i-minus": <path d="M5 12h14" />,
    "i-x": <path d="M6 6l12 12M18 6L6 18" />,
    "i-arrow": <path d="M5 12h14M13 6l6 6-6 6" />,
    "i-chat": <path d="M4 5h16v11H9l-5 4z" />,
    "i-shield": <><path d="M12 3l7.5 3v5.5c0 4.6-3.2 8.2-7.5 9.5-4.3-1.3-7.5-4.9-7.5-9.5V6z" /><path d="M9 12l2 2 4-4" /></>,
    "i-plus-c": <><circle cx="12" cy="12" r="9" /><path d="M12 8v8M8 12h8" /></>,
    "i-house": <><path d="M3 11l9-7 9 7v9H3z" /><path d="M9 20v-6h6v6" /></>,
    "i-car": <><path d="M4 14l2-5h12l2 5v4H4z" /><circle cx="7.5" cy="17.5" r="1.2" /><circle cx="16.5" cy="17.5" r="1.2" /></>,
    "i-scissor": <><circle cx="6" cy="7" r="2.6" /><circle cx="6" cy="17" r="2.6" /><path d="M8 8.5L20 18M8 15.5L20 6" /></>,
    "i-heart": <path d="M12 20s-7.5-4.6-7.5-10.2A4.2 4.2 0 0 1 12 7.3a4.2 4.2 0 0 1 7.5 2.5C19.5 15.4 12 20 12 20z" />,
    "i-syringe": <><path d="M18 2l4 4M15 5l4 4M3 21l3.5-.5L18 8l-3-3L3.5 17.5z" /><path d="M11 9l4 4" /></>,
    "i-bell": <><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" /><path d="M10 20.5a2 2 0 0 0 4 0" /></>,
    "i-star": <path d="M12 3.5l2.6 5.4 5.9.8-4.3 4.1 1 5.8L12 16.9 6.8 19.6l1-5.8-4.3-4.1 5.9-.8z" />,
  };
  return <svg aria-hidden="true" className="icon-sprite"><defs>{Object.entries(paths).map(([id, path]) => <symbol id={id} key={id} viewBox="0 0 24 24">{path}</symbol>)}</defs></svg>;
}

export default function HomePage() {
  const [catalog, setCatalog] = useState<Catalog>({ listings: [], products: [], sellers: [] });
  const [catalogState, setCatalogState] = useState<"loading" | "ready" | "error">("loading");
  const [reload, setReload] = useState(0);
  useEffect(() => {
    const controller = new AbortController();
    setCatalogState("loading");
    fetch("/api/catalog", { signal: controller.signal })
      .then(async response => {
        if (!response.ok) throw new Error("Catalogue unavailable");
        return await response.json() as Catalog;
      })
      .then(data => { setCatalog(data); setCatalogState("ready"); })
      .catch(() => { if (!controller.signal.aborted) setCatalogState("error"); });
    return () => controller.abort();
  }, [reload]);
  useEffect(() => {
    if (catalogState === "ready" && window.location.hash.startsWith("#listing-")) {
      document.getElementById(window.location.hash.slice(1))?.scrollIntoView();
    }
  }, [catalogState, catalog]);
  const { listings, products, sellers } = catalog;
  const [category, setCategory] = useState("All");
  const [pet, setPet] = useState("All");
  const [tab, setTab] = useState("all");
  const [query, setQuery] = useState("");
  const [subscription, setSubscription] = useState(false);
  const [cart, setCart] = useState<Record<string, number>>({});
  const [cartOpen, setCartOpen] = useState(false);
  const [toast, setToast] = useState("");
  const [booking, setBooking] = useState("");
  const [language, setLanguage] = useState("en");
  const isTelugu = language === "te";

  const showToast = (message: string) => { setToast(message); window.setTimeout(() => setToast(""), 2600); };
  const priceOf = (item: Product) => subscription && item.sub ? Math.round(item.price * .9) : item.price;
  const cartItems = products.filter((item) => cart[item.id]);
  const total = cartItems.reduce((sum, item) => sum + priceOf(item) * cart[item.id], 0);
  const listingResults = useMemo(() => listings.filter((item) =>
    (tab === "all" || item.type === tab) && (pet === "All" || item.pet === pet) &&
    (!query || `${item.title} ${item.area} ${item.seller}`.toLowerCase().includes(query.toLowerCase()))), [listings, pet, query, tab]);
  const productResults = products.filter((item) => category === "All" || item.cat === category);

  function addToCart(id: string) {
    setCart((current) => ({ ...current, [id]: (current[id] || 0) + 1 }));
    showToast(`${products.find((item) => item.id === id)?.name} added to cart`);
  }
  function updateQuantity(id: string, change: number) {
    setCart((current) => { const next = { ...current, [id]: (current[id] || 0) + change }; if (next[id] <= 0) delete next[id]; return next; });
  }
  const cartCount = Object.values(cart).reduce((sum, quantity) => sum + quantity, 0);

  return (
    <>
      <Head><title>Paw &amp; Pal | Pets, supplies and care in Visakhapatnam</title><meta name="description" content="Find verified pet sellers, shop everyday essentials, and book local pet care in Visakhapatnam." /><meta name="viewport" content="width=device-width, initial-scale=1" /><link rel="preconnect" href="https://fonts.googleapis.com"/><link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous"/><link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,600;12..96,700;12..96,800&amp;family=Inter:wght@400;500;600;700&amp;family=Noto+Sans+Telugu:wght@500;700&amp;display=swap" rel="stylesheet"/></Head>
      <IconSprite />
      <header className="nav"><div className="wrap nav-in">
        <a href="#top" className="logo"><span className="logo-mark"><Icon name="i-paw" /></span>Paw &amp; Pal</a>
        <nav className="nav-links" aria-label="Main navigation"><a href="#buy">{isTelugu ? "జంతువులు కొనండి" : "Buy pets"}</a><a href="#sellers">{isTelugu ? "విక్రేతలు" : "Sellers"}</a><a href="#shop">{isTelugu ? "షాప్" : "Shop"}</a><a href="#services">{isTelugu ? "సేవలు" : "Services"}</a><a href="#health">{isTelugu ? "ఆరోగ్యం" : "Health"}</a></nav>
        <div className="nav-right"><div className="lang" role="group" aria-label="Language"><button className={language === "en" ? "on" : ""} onClick={() => setLanguage("en")}>EN</button><button className={language === "te" ? "on" : ""} onClick={() => setLanguage("te")}>తెలుగు</button></div><button className="cart-btn" onClick={() => setCartOpen(true)} aria-label="Open cart"><Icon name="i-cart" /><span className="cart-count">{cartCount}</span></button></div>
      </div></header>
      <main id="top">
        <section className="hero"><div className="wrap hero-grid"><div>
          <p className="eyebrow">{isTelugu ? "విశాఖపట్నం · ఇప్పుడు డెలివరీ" : "Visakhapatnam · Delivering now"}</p><h1>{isTelugu ? <>మీ తదుపరి పెంపుడు జంతువును <em>ఆన్‌లైన్‌లో</em> కొనండి</> : <>Buy your next pet <em>online</em>, from trusted sellers</>}</h1>
          <p className="hero-sub">{isTelugu ? "విశాఖపట్నంలోని ధృవీకరించిన పెట్ షాపులు మరియు పెంపకందారుల నుంచి కుక్కపిల్లలు, పిల్లులు, పక్షులను చూడండి. విక్రేతతో చాట్ చేసి, మీకు దగ్గర్లో కలవండి." : "Browse puppies, kittens, birds and more from verified pet shops and breeders in Visakhapatnam. Chat with the seller, book a visit, and pay on delivery."}</p>
          <div className="hero-ctas"><a href="#buy" className="btn btn-coral">{isTelugu ? "జంతువులను చూడండి" : "Browse pets"} <Icon name="i-arrow" /></a><a href="#sellers" className="btn btn-line">{isTelugu ? "విక్రేతను కనుగొనండి" : "Find a seller"}</a></div>
          <div className="hero-meta"><div><b>Verified sellers</b>ID and vaccination details checked</div><div><b>Local pickup</b>Meet sellers in your area</div><div><b>Telugu support</b>Chat with local sellers</div></div>
        </div><div className="hero-art"><div className="hero-ring"/><div className="hero-photo"><img src="https://images.pexels.com/photos/39537892/pexels-photo-39537892.jpeg" alt="A golden retriever outdoors" /></div><div className="float f1"><div className="fi"><Icon name="i-shield" /></div><div><strong>Verified local sellers</strong><span>Find a trusted match nearby</span></div></div><div className="float f2"><div className="fi"><Icon name="i-pin" /></div><div><strong>Visakhapatnam listings</strong><span>Meet pets close to home</span></div></div></div></div></section>
        <div className="marquee" aria-hidden="true"><div className="marquee-track">{Array.from({ length: 2 }).map((_, index) => <span key={index}>Verified local sellers</span>).flatMap((item, index) => [item, <span key={`delivery-${index}`}>Local pet care</span>, <span key={`adoption-${index}`}>Adoption listings</span>, <span key={`telugu-${index}`}>Telugu and English support</span>])}</div></div>

        <section id="buy"><div className="wrap"><div className="sec-head"><div><p className="eyebrow">{isTelugu ? "పెంపుడు జంతువుల జాబితాలు" : "Pet listings"}</p><h2>{isTelugu ? "మీకు దగ్గర్లో కొత్త తోడును కనుగొనండి" : "Find your next companion, nearby"}</h2></div><div className="search-row"><div className="seg" id="segs">{[["all", isTelugu ? "అన్నీ" : "All"], ["sale", isTelugu ? "అమ్మకానికి" : "For sale"], ["adopt", isTelugu ? "దత్తత" : "Adopt"], ["mating", isTelugu ? "జత" : "Mating"]].map(([value, label]) => <button key={value} className={tab === value ? "on" : ""} onClick={() => setTab(value)}>{label}</button>)}</div><label className="search"><Icon name="i-search" /><input value={query} onChange={(event) => setQuery(event.target.value)} placeholder={isTelugu ? "జాతి లేదా ప్రాంతం వెతకండి" : "Search breed or area"} aria-label="Search listings" /></label></div></div>
          <div className="chips reveal" style={{ marginBottom: 28 }}>{["All", "Dogs", "Cats", "Birds", "Fish", "Rabbits", "Hamsters"].map((value) => <button className={`chip ${pet === value ? "on" : ""}`} key={value} onClick={() => setPet(value)}>{value}</button>)}</div>
          {catalogState === "loading" && <p role="status">Loading marketplace…</p>}
          {catalogState === "error" && <p role="alert">Could not load the marketplace. <button onClick={() => setReload(n => n + 1)}>Retry</button></p>}
          {catalogState === "ready" && listingResults.length === 0 && <p>No active listings match yet.</p>}
          <div className="grid4">{listingResults.map((item) => <article className="card transition-colors hover:border-[var(--leaf)]" key={item.id} id={`listing-${item.id}`}><div className="l-img">{item.img ? <img src={item.img} alt={item.alt} /> : <div className="l-photo-empty"><Icon name="i-paw" /> No photo yet</div>}<span className="l-badge">{item.breeder ? <><Icon name="i-shield" />Verified seller</> : "Seller"}</span></div><div className="l-body"><span className="p-meta">{{ sale: "For sale", adopt: "Adopt", mating: "Mating" }[item.type]}</span><h3>{item.title}</h3><span className="l-loc"><Icon name="i-pin" />{item.area || "Location not provided"}</span><span className="l-loc">Sold by {item.seller}</span><div className="l-foot"><b>{item.price}</b></div></div><div className="l-actions"><button className="wa" onClick={() => {
            const link = new URL(window.location.href);
            link.search = "";
            link.hash = `listing-${item.id}`;
            window.open(`https://wa.me/?text=${encodeURIComponent(`See ${item.title} on Paw & Pal: ${link}`)}`, "_blank", "noopener,noreferrer");
          }}><Icon name="i-chat" />Share</button><a className="msg" href={`pawandpal://listing/${item.id}`}>Open in app</a></div></article>)}</div>
          <div className="sec-head" id="sellers" style={{ marginTop: 88 }}><div><p className="eyebrow">Trusted locally</p><h2>Meet verified sellers</h2></div><p>Pet shops, shelters and breeders serving Visakhapatnam.</p></div><div className="grid4">{sellers.map(([name, kind, area, rating]) => <article className="card seller-card" key={name}><span className="seller-avatar">{name[0]}</span><h3>{name}</h3><p className="p-meta">{kind}</p><p className="l-loc"><Icon name="i-pin" />{area}, Visakhapatnam</p><p><b>★ {rating}</b> rating · Verified</p><button className="btn btn-line" onClick={() => { setQuery(name); document.querySelector("#buy")?.scrollIntoView({ behavior: "smooth" }); }}>See their pets</button></article>)}</div>
        </div></section>

        <section id="shop"><div className="wrap"><div className="sec-head"><div><p className="eyebrow">The pet store</p><h2>Shop essentials for every day</h2></div><p>Food, litter and care essentials, delivered across the city.</p></div><div className="shop-tools"><div className="chips">{categories.map((value) => <button className={`chip ${category === value ? "on" : ""}`} key={value} onClick={() => setCategory(value)}>{value}</button>)}</div><label className="switch"><input type="checkbox" checked={subscription} onChange={(event) => setSubscription(event.target.checked)} /><span className="track"/><span>Subscribe &amp; save 10%<small>Food and litter, delivered on schedule</small></span></label></div>
          <div className="grid4">{productResults.map((item) => <article className="card" key={item.id}><div className="p-tile" style={{ background: `${item.color}1f`, color: item.color }}><Icon name={item.icon} /></div><div className="p-body"><span className="p-meta">{item.cat} · ★ {item.rating}</span><h3>{item.name}</h3><div className="price"><b>₹{priceOf(item).toLocaleString("en-IN")}</b>{subscription && item.sub && <><s>₹{item.price.toLocaleString("en-IN")}</s><span className="sub">Subscribe</span></>}</div><button className="add" onClick={() => addToCart(item.id)}><Icon name="i-plus" />Add to cart</button></div></article>)}</div>
        </div></section>
        <section style={{ paddingTop: 0 }}><div className="wrap"><div className="band"><div><p className="eyebrow">Auto-reorder</p><h2>Never run out of food or litter again</h2><p>Choose a food or litter product and save 10% when you subscribe.</p><ul className="steps"><li><span className="ck"><Icon name="i-check" /></span>Change or skip a delivery</li><li><span className="ck"><Icon name="i-check" /></span>Pay by UPI, card or cash on delivery</li><li><span className="ck"><Icon name="i-check" /></span>Get reminders before each order</li></ul></div><div className="sched"><h4>Example subscription</h4><div className="row"><div>Chicken &amp; Rice 3kg<br/><span>Every 30 days</span></div><b>₹1,124</b></div><div className="row"><div>Clumping litter 5L<br/><span>Every 21 days</span></div><b>₹494</b></div><div className="save"><div><small>Subscription savings</small><b>10% off</b></div><Icon name="i-heart" /></div></div></div></div></section>

        <section id="services"><div className="wrap"><div className="sec-head"><div><p className="eyebrow">Care services</p><h2>Vets, groomers and sitters, booked in a minute</h2></div><p>Choose a local service and request a booking.</p></div><div className="grid4">{services.map(([name, desc, from, icon, bg, fg]) => <article className="card svc" key={name}><div className="svc-ic" style={{ background: bg, color: fg }}><Icon name={icon} /></div><h3>{name}</h3><p>{desc}</p><div className="price"><span className="p-meta">From</span><b>{from}</b></div><button className="btn btn-dark btn-sm" onClick={() => setBooking(name)}>Book now</button></article>)}</div></div></section>
        <section id="health"><div className="wrap health"><div><p className="eyebrow">Pet health card</p><h2>Every vaccine and vet visit, in one place</h2><p>Keep a sample of your pet’s health records together and get reminders before a booster is due.</p><div className="records"><div className="rec"><span className="fi"><Icon name="i-bell" /></span><div><strong>Reminder set</strong><span>Rabies booster due in 12 days</span></div></div><div className="rec"><span className="fi"><Icon name="i-shield" /></span><div><strong>Vet record uploaded</strong><span>Clinic visit · Dr. Rao</span></div></div></div></div><div><div className="pet"><div className="pet-photo"><img src="https://images.pexels.com/photos/26965517/pexels-photo-26965517.jpeg" alt="Bruno the golden retriever" /></div><div><h3>Bruno</h3><div className="sub">Golden Retriever · 3 years · 28 kg</div><div className="vac"><div className="r"><span>Rabies</span><span className="s s-due">Due in 12 days</span></div><div className="bar"><i style={{ width: "80%" }} /></div><div className="r"><span>DHPP</span><span className="s s-ok">Done</span></div><div className="bar"><i style={{ width: "100%" }} /></div></div></div></div><p style={{ marginTop: 14, fontSize: 14, color: "var(--muted)" }}>Sample pet health profile.</p></div></div></section>
        <section id="community"><div className="wrap two"><div className="panel lost"><p className="eyebrow">Lost and found</p><h3>Lost a pet? Alert people nearby.</h3><p>Community posts help owners share a photo and the last place their pet was seen.</p><div className="lost-card"><div className="ph"><img src="https://images.pexels.com/photos/12652942/pexels-photo-12652942.jpeg" alt="White and orange cat" /></div><div><strong>Milo, orange and white cat</strong><span>Last seen near Rushikonda Beach Road</span><button onClick={() => showToast("Owner notified that you spotted Milo (demo)")}>I’ve seen him</button></div></div></div><div className="panel comm"><div className="comm-photo"><img src="https://images.pexels.com/photos/7788612/pexels-photo-7788612.jpeg" alt="An owner with their dog" /></div><p className="eyebrow">Community</p><h3>Ask a vet, or a fellow owner</h3>{[["Can my puppy eat curd rice?", "Vet answer"], ["Best litter for a sensitive cat?", "4 owners replied"], ["Pet-friendly cafes in Vizag?", "Directory updated"]].map(([question, meta]) => <div className="q" key={question}><div><b>{question}</b><span>{meta}</span></div></div>)}</div></div></section>
        <section style={{ paddingTop: 0 }}><div className="wrap"><div className="member"><div className="l"><p className="eyebrow">Paw &amp; Pal Plus</p><h2>Free delivery, better prices, and vet help when you need it</h2><p>One simple membership for owners who shop often.</p></div><div className="r"><div className="perk"><span className="ck"><Icon name="i-check" /></span>Free delivery on every order</div><div className="perk"><span className="ck"><Icon name="i-check" /></span>Extra 5% off food and grooming</div><div className="perk"><span className="ck"><Icon name="i-check" /></span>One vet consultation a month</div><div className="price-line">₹299 <small>per month</small></div><button className="btn btn-dark" onClick={() => showToast("Membership checkout is a demo")}>Start membership</button></div></div></div></section>
      </main>
      <footer><div className="wrap"><div className="f-grid"><div><a href="#top" className="logo"><span className="logo-mark"><Icon name="i-paw" /></span>Paw &amp; Pal</a><p>A local pet platform for Visakhapatnam.</p></div><div><h4>Explore</h4><ul><li><a href="#buy">Pets</a></li><li><a href="#sellers">Sellers</a></li><li><a href="#shop">Shop</a></li><li><a href="#services">Services</a></li></ul></div><div><h4>Pet care</h4><ul><li><a href="#health">Health card</a></li><li><a href="#community">Community</a></li><li>Seller rules</li><li>Contact us</li></ul></div><div><h4>Get offers</h4><form className="news" onSubmit={(event) => { event.preventDefault(); showToast("You are on the list for offers"); }}><input type="text" placeholder="Phone or email" aria-label="Phone or email" required/><button>Join</button></form></div></div><div className="f-bottom"><span>© Paw &amp; Pal. Website preview.</span><span>Marketplace listings use Supabase. Bookings and checkout are previews.</span></div></div></footer>
      {cartOpen && <><button className="overlay on" aria-label="Close cart" onClick={() => setCartOpen(false)} /><aside className="drawer on" aria-label="Cart"><div className="dr-head"><h3>Your cart</h3><button className="x" onClick={() => setCartOpen(false)} aria-label="Close cart"><Icon name="i-x" /></button></div><div className="dr-list">{cartItems.length ? cartItems.map((item) => <div className="ci" key={item.id}><div className="sw" style={{ background: item.color }}><Icon name={item.icon}/></div><div><strong>{item.name}</strong><span>₹{priceOf(item).toLocaleString("en-IN")}</span><div className="qty"><button onClick={() => updateQuantity(item.id, -1)} aria-label="Remove one"><Icon name="i-minus" /></button><b>{cart[item.id]}</b><button onClick={() => updateQuantity(item.id, 1)} aria-label="Add one"><Icon name="i-plus" /></button></div></div><b>₹{(priceOf(item) * cart[item.id]).toLocaleString("en-IN")}</b></div>) : <div className="dr-empty"><Icon name="i-cart"/><p>Your cart is empty.<br/>Add something your pet will love.</p></div>}</div><div className="dr-foot"><div className="tot"><span>Subtotal</span><span>₹{total.toLocaleString("en-IN")}</span></div><small>{total >= 499 ? "Free delivery applied. Checkout is a demo." : `Add ₹${(499 - total).toLocaleString("en-IN")} more for free delivery.`}</small><button className="btn btn-coral btn-block" onClick={() => showToast(cartCount ? "Checkout is a demo on this site" : "Add something to your cart first")}>Checkout</button></div></aside></>}
      {booking && <div className="modal-backdrop" onClick={() => setBooking("")}><form className="booking-modal" onSubmit={(event) => { event.preventDefault(); setBooking(""); showToast("Booking request sent (demo)"); }} onClick={(event) => event.stopPropagation()}><p className="eyebrow">Book a service</p><h3>{booking}</h3><label>Your name<input required placeholder="Name" /></label><label>Phone number<input required inputMode="tel" placeholder="Phone" /></label><label>Preferred date<input required type="date" /></label><label>Visit type<select><option>Home visit</option><option>Clinic or salon</option></select></label><div className="btns-row"><button type="button" className="btn btn-line" onClick={() => setBooking("")}>Cancel</button><button className="btn btn-coral">Send request</button></div></form></div>}
      {toast && <div className="toast on"><Icon name="i-check"/><span>{toast}</span></div>}
    </>
  );
}
