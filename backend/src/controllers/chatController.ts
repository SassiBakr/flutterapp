import { Request, Response } from 'express';
import { ChatService } from '../services/chatService';

export const listMessages = async (req: Request, res: Response) => {
  const items = await ChatService.list(req.params.repairId);
  res.json(items);
};

export const postMessage = async (req: Request, res: Response) => {
  const { body } = req.body;
  const msg = await ChatService.post(req.params.repairId, req.user!.id, body);
  res.status(201).json(msg);
};

