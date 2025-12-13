import { Request, Response } from 'express';
import { FileService } from '../services/fileService';

export const uploadFile = async (req: Request, res: Response) => {
  const file = req.file;
  if (!file) return res.status(400).json({ message: 'No file' });
  const result = await FileService.upload(file.originalname);
  res.json(result);
};

