import { Router } from 'express';
import { auth, requireRole } from '../middleware/auth';
import { deleteOffer, listOffers, upsertOffer } from '../controllers/offerController';

const router = Router();
router.get('/', auth, listOffers);
router.post('/', auth, requireRole('ADMIN'), upsertOffer);
router.put('/:id', auth, requireRole('ADMIN'), upsertOffer);
router.delete('/:id', auth, requireRole('ADMIN'), deleteOffer);
export default router;

