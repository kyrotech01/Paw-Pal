import type { NextApiRequest, NextApiResponse } from "next";
import type { Catalog } from "../../lib/marketplace";

type Related = Record<string, unknown> | null;
type ListingRow = {
  id: string; title: string; purpose: string; price: number | null;
  adoption_fee: number | null; stud_fee: number | null; city: string | null;
  pet_categories: Related; seller_profiles: Related;
  listing_media: { url: string; is_video: boolean; sort_order: number }[] | null;
};
type ProductRow = {
  id: string; name: string; price: number; rating_avg: number;
  product_categories: Related;
};
type SellerRow = {
  business_name: string; type: string; city: string | null; rating_avg: number;
};

const productIcons: Record<string, string> = {
  Food: "i-sack", Litter: "i-drop", Treats: "i-bone", Toys: "i-ball",
  Beds: "i-bed", Grooming: "i-drop", Health: "i-plus-c",
};
const petLabels: Record<string, string> = {
  Dog: "Dogs", Cat: "Cats", Bird: "Birds", Fish: "Fish", Rabbit: "Rabbits", Hamster: "Hamsters",
};

async function readTable<T>(table: string, params: Record<string, string>): Promise<T[]> {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_PUBLISHABLE_KEY;
  if (!url || !key) throw new Error("Catalogue connection is not configured.");
  const endpoint = new URL(`/rest/v1/${table}`, url);
  endpoint.search = new URLSearchParams(params).toString();
  const response = await fetch(endpoint, {
    headers: { apikey: key },
    cache: "no-store",
    signal: AbortSignal.timeout(15000),
  });
  if (!response.ok) throw new Error("Catalogue could not be loaded.");
  return await response.json() as T[];
}

export default async function handler(req: NextApiRequest, res: NextApiResponse<Catalog | { error: string }>) {
  if (req.method !== "GET") {
    res.setHeader("Allow", "GET");
    res.status(405).json({ error: "Method not allowed." });
    return;
  }
  try {
    const [listings, products, sellers] = await Promise.all([
      readTable<ListingRow>("pet_listings", {
        select: "id,title,purpose,price,adoption_fee,stud_fee,city,pet_categories(name),seller_profiles(business_name,verification),listing_media(url,is_video,sort_order)",
        status: "eq.active", limit: "100",
      }),
      readTable<ProductRow>("products", {
        select: "id,name,price,rating_avg,product_categories(name)", is_active: "eq.true", limit: "100",
      }),
      readTable<SellerRow>("seller_profiles", {
        select: "business_name,type,city,rating_avg", verification: "eq.verified", limit: "100",
      }),
    ]);
    const catalog: Catalog = {
      listings: listings.map(row => {
        const amount = row.purpose === "adoption" ? row.adoption_fee : row.purpose === "mating" ? row.stud_fee : row.price;
        const photo = [...(row.listing_media ?? [])].filter(m => !m.is_video && m.url)
          .sort((a, b) => (a.sort_order ?? 0) - (b.sort_order ?? 0))[0]?.url ?? "";
        return {
          id: row.id,
          pet: petLabels[String(row.pet_categories?.name)] ?? "Other",
          title: row.title,
          type: row.purpose === "adoption" ? "adopt" : row.purpose === "mating" ? "mating" : "sale",
          price: amount == null ? "On request" : amount === 0 ? "Free" : `₹${Number(amount).toLocaleString("en-IN")}`,
          area: row.city ?? "",
          seller: String(row.seller_profiles?.business_name ?? "Seller"),
          breeder: row.seller_profiles?.verification === "verified",
          img: photo,
          alt: row.title,
        };
      }),
      products: products.map(row => {
        const cat = String(row.product_categories?.name ?? "Other");
        return { id: row.id, name: row.name, cat, icon: productIcons[cat] ?? "i-sack",
          color: "#2f8f74", price: Number(row.price), sub: false,
          rating: Number(row.rating_avg ?? 0).toFixed(1) };
      }),
      sellers: sellers.map(row => [row.business_name, row.type.replaceAll("_", " "),
        row.city ?? "", Number(row.rating_avg ?? 0).toFixed(1)]),
    };
    res.setHeader("Cache-Control", "no-store");
    res.status(200).json(catalog);
  } catch {
    res.status(502).json({ error: "Could not load the marketplace. Check the local Supabase configuration and try again." });
  }
}
