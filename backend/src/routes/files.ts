import { Router } from 'express';
import multer from 'multer';
import { auth } from '../middleware/auth';
import { uploadFile } from '../controllers/fileController';

const upload = multer({ storage: multer.memoryStorage() });
const router = Router();
router.post('/', auth, upload.single('file'), uploadFile);
export default router;

