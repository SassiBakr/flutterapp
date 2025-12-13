import { v4 as uuid } from 'uuid';

export interface Offer {
  id: string;
  title: string;
  description?: string;
  discount: number;
  startDate: string;
  endDate: string;
  active: boolean;
}

const offers: Offer[] = [
  {
    id: 'o1',
    title: 'Réduction batterie',
    description: '15% sur les batteries',
    discount: 15,
    startDate: new Date().toISOString(),
    endDate: new Date(Date.now() + 1000 * 60 * 60 * 24 * 30).toISOString(),
    active: true,
  },
];

export const OfferService = {
  list: async () => offers,
  upsert: async (offer: Offer) => {
    const index = offers.findIndex((o) => o.id === offer.id);
    if (index === -1) {
      offers.push({ ...offer, id: uuid() });
    } else {
      offers[index] = offer;
    }
    return offer;
  },
  delete: async (id: string) => {
    const idx = offers.findIndex((o) => o.id === id);
    if (idx >= 0) offers.splice(idx, 1);
  },
};

