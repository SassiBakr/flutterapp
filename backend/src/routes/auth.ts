import { Router } from 'express';
import { login, me, register, resetPassword } from '../controllers/authController';
import { auth } from '../middleware/auth';

const router = Router();
router.post('/register', register);
router.post('/login', login);
router.post('/reset', resetPassword);
router.get('/me', auth, me);
export default router;

