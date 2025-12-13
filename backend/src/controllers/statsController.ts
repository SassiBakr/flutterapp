import { Request, Response } from 'express';
import { StatsService } from '../services/statsService';

export const getStats = async (_: Request, res: Response) => {
  const [repairs, satisfaction, split, techs] = await Promise.all([
    StatsService.repairsByMonth(),
    StatsService.satisfaction(),
    StatsService.interventionsSplit(),
    StatsService.techniciansPerformance(),
  ]);
  res.json({ repairs, satisfaction, split, techs });
};

