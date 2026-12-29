export type Listing = {
  id: string;
  pet: string;
  title: string;
  type: "sale" | "adopt" | "mating";
  price: string;
  area: string;
  seller: string;
  breeder: boolean;
  img: string;
  alt: string;
};

export type Product = {
  id: string;
  name: string;
  cat: string;
  icon: string;
  color: string;
  price: number;
  sub: boolean;
  rating: string;
};

export type Catalog = {
  listings: Listing[];
  products: Product[];
  sellers: string[][];
};
