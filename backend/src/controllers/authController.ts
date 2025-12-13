import { Request, Response } from 'express';
import { AuthService } from '../services/authService';

export const register = async (req: Request, res: Response) => {
  const { email, password } = req.body;
  try {
    const result = await AuthService.register(email, password);
    res.json(result);
  } catch (e: any) {
    res.status(400).json({ message: e.message });
  }
};

export const login = async (req: Request, res: Response) => {
  const { email, password } = req.body;
  try {
    const result = await AuthService.login(email, password);
    res.json(result);
  } catch (e: any) {
    res.status(400).json({ message: e.message });
  }
};

export const me = async (req: Request, res: Response) => {
  try {
    const user = await AuthService.me(req.user!.id);
    res.json(user);
  } catch (e: any) {
    res.status(404).json({ message: e.message });
  }
};

export const resetPassword = async (req: Request, res: Response) => {
  const { email } = req.body;
  try {
    const result = await AuthService.reset(email);
    res.json(result);
  } catch (e: any) {
    res.status(400).json({ message: e.message });
  }
};

