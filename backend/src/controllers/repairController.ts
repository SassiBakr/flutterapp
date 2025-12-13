import { Request, Response } from 'express';
import { RepairService } from '../services/repairService';

export const listRepairs = async (req: Request, res: Response) => {
  const { status, type } = req.query;
  const list = await RepairService.list({
    status: status as any,
    type: type as any,
  });
  res.json(list);
};

export const getRepair = async (req: Request, res: Response) => {
  const repair = await RepairService.get(req.params.id);
  if (!repair) return res.status(404).json({ message: 'Not found' });
  res.json(repair);
};

export const createRepair = async (req: Request, res: Response) => {
  const payload = req.body;
  const repair = await RepairService.create(payload);
  res.status(201).json(repair);
};

export const updateRepairStatus = async (req: Request, res: Response) => {
  const { status } = req.body;
  try {
    const repair = await RepairService.updateStatus(req.params.id, status);
    res.json(repair);
  } catch (e: any) {
    res.status(400).json({ message: e.message });
  }
};

// Stubs for history, RLV, quality, notes
export const listHistory = async (_: Request, res: Response) => res.json([]);
export const createRlv = async (_: Request, res: Response) => res.json({ message: 'RLV créée' });
export const approveRlv = async (_: Request, res: Response) => res.json({ message: 'RLV approuvée' });
export const qualityCheck = async (_: Request, res: Response) => res.json({ message: 'Contrôle qualité enregistré' });
export const addNote = async (_: Request, res: Response) => res.json({ message: 'Note ajoutée' });

