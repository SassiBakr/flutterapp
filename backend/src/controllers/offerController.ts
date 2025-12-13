import { Request, Response } from 'express';
import { OfferService } from '../services/offerService';

export const listOffers = async (_: Request, res: Response) => {
  const offers = await OfferService.list();
  res.json(offers);
};

export const upsertOffer = async (req: Request, res: Response) => {
  const offer = await OfferService.upsert(req.body);
  res.json(offer);
};

export const deleteOffer = async (req: Request, res: Response) => {
  await OfferService.delete(req.params.id);
  res.status(204).end();
};

