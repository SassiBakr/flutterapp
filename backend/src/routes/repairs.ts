import { Router } from 'express';
import { auth, requireRole } from '../middleware/auth';
import {
  addNote,
  approveRlv,
  createRepair,
  createRlv,
  getRepair,
  listHistory,
  listRepairs,
  qualityCheck,
  updateRepairStatus,
} from '../controllers/repairController';

const router = Router();
router.get('/', auth, listRepairs);
router.get('/:id', auth, getRepair);
router.post('/', auth, requireRole('ADMIN', 'TECH'), createRepair);
router.patch('/:id/status', auth, requireRole('ADMIN', 'TECH'), updateRepairStatus);
router.get('/:id/history', auth, listHistory);
router.post('/:id/rlv', auth, createRlv);
router.post('/:id/rlv/approve', auth, requireRole('CUSTOMER'), approveRlv);
router.post('/:id/quality', auth, requireRole('ADMIN'), qualityCheck);
router.post('/:id/notes', auth, addNote);
export default router;

