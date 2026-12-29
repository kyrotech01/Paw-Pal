import Head from "next/head";
import type { GetServerSideProps } from "next";
import { createClient } from "@supabase/supabase-js";
import { useEffect, useMemo, useState } from "react";

type Props = { url: string; publicKey: string };
type Seller = { id: string; owner_id: string; business_name: string; type: string; city: string | null; state: string | null; pincode: string | null; description: string | null; verification: string };
type PrivateDetails = { phone: string | null; whatsapp: string | null; address: string | null; pincode: string | null; gst_number: string | null; license_number: string | null; kyc_doc_url: string | null };
type Listing = { id: string; title: string; city: string | null; purpose: string; status: string; seller_id: string };
type Tab = "sellers" | "listings";

export const getServerSideProps: GetServerSideProps<Props> = async () => ({
  props: { url: process.env.SUPABASE_URL ?? "", publicKey: process.env.SUPABASE_PUBLISHABLE_KEY ?? "" }
});

function safeLink(value: string | null | undefined) {
  try {
    const url = new URL(value ?? "");
    return ["https:", "http:"].includes(url.protocol) ? url.href : undefined;
  } catch { return undefined; }
}

export default function AdminWorkspace({ url, publicKey }: Props) {
  const db = useMemo(() => url && publicKey ? createClient(url, publicKey) : null, [url, publicKey]);
  const [ready, setReady] = useState(false);
  const [admin, setAdmin] = useState(false);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [tab, setTab] = useState<Tab>("sellers");
  const [sellers, setSellers] = useState<Seller[]>([]);
  const [listings, setListings] = useState<Listing[]>([]);
  const [selected, setSelected] = useState<string | null>(null);
  const [details, setDetails] = useState<PrivateDetails | null>(null);
  const [ownerName, setOwnerName] = useState("");
  const [photos, setPhotos] = useState<string[]>([]);
  const [documentUrl, setDocumentUrl] = useState("");
  const [documentPdf, setDocumentPdf] = useState(false);
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const [pendingOnly, setPendingOnly] = useState(true);

  useEffect(() => {
    if (!db) { setReady(true); return; }
    let active = true;
    async function check(id?: string) {
      const result = id ? await db!.from("profiles").select("role").eq("id", id).maybeSingle() : null;
      if (active) {
        setAdmin(result?.data?.role === "admin");
        setReady(true);
      }
    }
    void db.auth.getSession().then(({ data }) => check(data.session?.user.id));
    const { data } = db.auth.onAuthStateChange((_event, session) => {
      setTimeout(() => { if (active) void check(session?.user.id); }, 0);
    });
    return () => { active = false; data.subscription.unsubscribe(); };
  }, [db]);

  async function load() {
    if (!db) return;
    const [s, l] = await Promise.all([
      db.from("seller_profiles").select("id,owner_id,business_name,type,city,state,pincode,description,verification").order("created_at", { ascending: false }),
      db.from("pet_listings").select("id,title,city,purpose,status,seller_id").order("created_at", { ascending: false })
    ]);
    if (s.error || l.error) { setMessage("Could not load review queues. Please try again."); return; }
    setSellers((s.data ?? []) as Seller[]);
    setListings((l.data ?? []) as Listing[]);
  }
  useEffect(() => { if (admin) void load(); else { setSellers([]); setListings([]); setSelected(null); setDetails(null); } }, [admin, db]);

  async function selectRecord(id: string) {
    if (!db) return;
    setSelected(id); setDetails(null); setOwnerName(""); setPhotos([]); setDocumentUrl(""); setDocumentPdf(false); setMessage("");
    if (tab === "sellers") {
      const seller = sellers.find(s => s.id === id);
      const [p, n] = await Promise.all([
        db.from("seller_private").select("phone,whatsapp,address,pincode,gst_number,license_number,kyc_doc_url").eq("seller_id", id).maybeSingle(),
        seller ? db.from("profiles").select("full_name").eq("id", seller.owner_id).maybeSingle() : Promise.resolve({ data: null, error: null })
      ]);
      if (p.error || n.error) setMessage("Some application details could not be loaded.");
      setDetails(p.data as PrivateDetails | null);
      setOwnerName(String(n.data?.full_name ?? ""));
      const reference = p.data?.kyc_doc_url as string | null | undefined;
      if (reference?.startsWith("storage://kyc-docs/")) {
        const path = reference.slice("storage://kyc-docs/".length);
        const document = await db.storage.from("kyc-docs").createSignedUrl(path, 300);
        if (document.error) setMessage("Could not preview the KYC document.");
        else {
          setDocumentUrl(document.data.signedUrl);
          setDocumentPdf(path.toLowerCase().endsWith(".pdf"));
        }
      } else if (safeLink(reference)) {
        setDocumentUrl(safeLink(reference)!);
        setDocumentPdf(reference!.split("?")[0].toLowerCase().endsWith(".pdf"));
      }
    } else {
      const m = await db.from("listing_media").select("url,is_video,sort_order").eq("listing_id", id).order("sort_order");
      if (m.error) setMessage("Could not load listing media.");
      setPhotos((m.data ?? []).filter(x => !x.is_video).map(x => String(x.url)).filter(x => !!safeLink(x)));
    }
  }

  async function decide(value: string) {
    if (!db || !selected || busy) return;
    setBusy(true); setMessage("");
    const result = tab === "sellers"
      ? await db.from("seller_profiles").update({ verification: value, verified_at: value === "verified" ? new Date().toISOString() : null }).eq("id", selected).select("id").maybeSingle()
      : await db.from("pet_listings").update({ status: value }).eq("id", selected).select("id").maybeSingle();
    if (result.error || !result.data) setMessage("The decision could not be saved. Please try again.");
    else { setMessage("Decision saved."); setSelected(null); setDetails(null); await load(); }
    setBusy(false);
  }

  async function signIn(event: React.FormEvent) {
    event.preventDefault();
    if (!db) return;
    setBusy(true); setMessage("");
    const result = await db.auth.signInWithPassword({ email, password });
    if (result.error) setMessage(result.error.message);
    else { setPassword(""); setMessage("Signed in. Admin accounts can open the dashboard."); }
    setBusy(false);
  }

  const seller = sellers.find(s => s.id === selected);
  const listing = listings.find(l => l.id === selected);
  const visibleSellers = sellers.filter(s => !pendingOnly || s.verification === "pending");
  const visibleListings = listings.filter(l => !pendingOnly || l.status === "pending_review");
  const field = (label: string, value: string | null | undefined) => <div className="admin-detail-field" key={label}><small>{label}</small><strong>{value || "Not provided"}</strong></div>;

  return <div className="admin-shell">
    <Head><title>Admin dashboard | Paw &amp; Pal</title><meta name="robots" content="noindex" /></Head>
    <aside className="admin-sidebar">
      <a className="admin-brand" href="/"><span>🐾</span> Paw &amp; Pal</a>
      <p className="admin-kicker">Workspace</p>
      {admin && <nav aria-label="Admin sections">{(["sellers", "listings"] as Tab[]).map(t =>
        <button key={t} className={tab === t ? "active" : ""} onClick={() => { setTab(t); setSelected(null); setDetails(null); setMessage(""); }}>{t === "sellers" ? "Seller applications" : "Pet listings"}</button>)}</nav>}
      {admin && <button onClick={() => void db?.auth.signOut()}>Sign out</button>}
    </aside>
    <main className="admin-main">
      <div className="admin-topline"><span>PAW &amp; PAL / OPERATIONS</span><span className="admin-badge">Live workspace</span></div>
      <h1>Admin dashboard</h1>
      <p className="admin-sub">Review seller applications and pet listings.</p>
      {!ready ? <p>Loading account…</p> : !db ? <p className="admin-notice">Supabase is not configured.</p> : !admin ?
        <section className="admin-panel admin-login">
          <h2>Admin sign in</h2>
          <form onSubmit={signIn}>
            <label>Email<input type="email" required value={email} onChange={e => setEmail(e.target.value)} /></label>
            <label>Password<input type="password" required value={password} onChange={e => setPassword(e.target.value)} /></label>
            <button className="admin-primary" disabled={busy}>Sign in</button>
          </form>
          {message && <p role="status">{message}</p>}
          <button className="admin-secondary" onClick={() => { void db.auth.signOut(); setMessage("Signed out."); }}>Sign out of current account</button>
        </section> : <>
        <section className="admin-stats">
          <button className="admin-stat" onClick={() => { setTab("sellers"); setSelected(null); setPendingOnly(true); }}><span>Sellers to verify</span><strong>{sellers.filter(s => s.verification === "pending").length}</strong></button>
          <button className="admin-stat" onClick={() => { setTab("listings"); setSelected(null); setPendingOnly(true); }}><span>Listings to approve</span><strong>{listings.filter(l => l.status === "pending_review").length}</strong></button>
        </section>
        <section className="admin-panel">
          <div className="admin-panel-head"><div><p className="admin-kicker">Review queue</p><h2>{tab === "sellers" ? "Seller applications" : "Pet listings"}</h2></div>
            <button className="admin-secondary" onClick={() => { setMessage(""); void load(); }}>Refresh</button>
          </div>
          <div className="admin-filters"><label><input type="checkbox" checked={pendingOnly} onChange={e => setPendingOnly(e.target.checked)} /> Pending only</label></div>
          <div className="admin-rows">
            {tab === "sellers" ? visibleSellers.map(s => <article className="admin-row" key={s.id}>
              <div className="admin-row-info"><h3>{s.business_name}</h3><p>{[s.type.replaceAll("_", " "), s.city].filter(Boolean).join(" · ")}</p></div>
              <span className="admin-status">{s.verification}</span>
              <button className="admin-secondary" onClick={() => void selectRecord(s.id)}>Review</button>
            </article>) : visibleListings.map(l => <article className="admin-row" key={l.id}>
              <div className="admin-row-info"><h3>{l.title}</h3><p>{[l.city, l.purpose, sellers.find(s => s.id === l.seller_id)?.business_name].filter(Boolean).join(" · ")}</p></div>
              <span className="admin-status">{l.status.replaceAll("_", " ")}</span>
              <button className="admin-secondary" onClick={() => void selectRecord(l.id)}>Review</button>
            </article>)}
            {(tab === "sellers" ? visibleSellers.length : visibleListings.length) === 0 && <p className="admin-empty">No matching submissions.</p>}
          </div>
          {selected && (tab === "sellers" ? seller && <section className="admin-detail">
            <h2>{seller.business_name}</h2>
            <div className="admin-detail-grid">
              {field("Seller name", ownerName)}{field("Shop type", seller.type.replaceAll("_", " "))}
              {field("City", seller.city)}{field("State", seller.state)}{field("Shop address", details?.address)}
              {field("Pincode", details?.pincode ?? seller.pincode)}{field("Phone", details?.phone)}
              {field("WhatsApp", details?.whatsapp)}{field("GST number", details?.gst_number)}
              {field("License number", details?.license_number)}{field("Description", seller.description)}
            </div>
            {documentUrl ? <div className="admin-document">
              <h3>KYC document</h3>
              {documentPdf ? <iframe src={documentUrl} title="KYC document preview" />
                : <img src={documentUrl} alt="KYC document preview" />}
              <a href={documentUrl} target="_blank" rel="noreferrer">Open document</a>
            </div> : <p>{details?.kyc_doc_url ? "Document preview unavailable." : "KYC document not provided."}</p>}
            <p>Checklist · Shop {seller.business_name && seller.city ? "✓" : "—"} · Phone {details?.phone ? "✓" : "—"} · KYC {details?.kyc_doc_url ? "✓" : "—"}</p>
            <div className="admin-actions">
              {seller.verification === "pending" && <><button className="admin-primary" disabled={busy || !seller.city || !details?.phone || !details?.kyc_doc_url} onClick={() => void decide("verified")}>Approve seller</button>
              <button className="admin-secondary" disabled={busy} onClick={() => void decide("rejected")}>Reject</button></>}
              <button className="admin-secondary" onClick={() => setSelected(null)}>Close</button>
            </div>
          </section> : listing && <section className="admin-detail">
            <h2>{listing.title}</h2><p>{listing.city} · {listing.purpose} · {listing.status}</p>
            <div className="admin-photos">{photos.map(p => <img key={p} src={p} alt={listing.title} />)}</div>
            {photos.length === 0 && <p>No photos attached.</p>}
            <div className="admin-actions">
              {listing.status === "pending_review" && <><button className="admin-primary" disabled={busy} onClick={() => void decide("active")}>Approve listing</button>
              <button className="admin-secondary" disabled={busy} onClick={() => void decide("rejected")}>Reject</button></>}
              <button className="admin-secondary" onClick={() => setSelected(null)}>Close</button>
            </div>
          </section>)}
          {message && <p className="admin-message" role="status">{message}</p>}
        </section>
      </>}
    </main>
  </div>;
}

