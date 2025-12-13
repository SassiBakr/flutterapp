import { Router } from 'express';
import { auth, requireRole } from '../middleware/auth';
import { getStats } from '../controllers/statsController';

const router = Router();
router.get('/', auth, requireRole('ADMIN'), getStats);
export default router;

