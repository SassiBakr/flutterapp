import { Router } from 'express';
import { auth } from '../middleware/auth';
import { listMessages, postMessage } from '../controllers/chatController';

const router = Router({ mergeParams: true });
router.get('/:repairId/messages', auth, listMessages);
router.post('/:repairId/messages', auth, postMessage);
export default router;

