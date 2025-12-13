// backend/routes/profile.js
const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const authMiddleware = require('../middleware/auth');

// Créer le dossier uploads s'il n'existe pas
const uploadDir = 'uploads/profiles';
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, 'profile-' + uniqueSuffix + path.extname(file.originalname));
  }
});

const upload = multer({
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB au lieu de 5MB
  fileFilter: (req, file, cb) => {
    const filetypes = /jpeg|jpg|png|gif/;
    const mimetype = filetypes.test(file.mimetype);
    const extname = filetypes.test(path.extname(file.originalname).toLowerCase());
    
    if (mimetype && extname) {
      return cb(null, true);
    }
    cb(new Error('Format de fichier invalide. Utilisez JPG, PNG ou GIF'));
  }
});

router.get('/profile', authMiddleware, async (req, res) => {
  try {
    const [users] = await global.pool.query(
      'SELECT id, nom, prenom, email, telephone, adresse, photo_url, type_user, created_at FROM users WHERE id = ?',
      [req.userId]
    );
    
    if (users.length === 0) {
      return res.status(404).json({ message: 'Utilisateur non trouvé' });
    }
    
    res.json({ user: users[0] });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ message: 'Erreur lors de la récupération du profil' });
  }
});

router.put('/profile/update', authMiddleware, async (req, res) => {
  try {
    const { nom, prenom, email, telephone, adresse } = req.body;
    
    await global.pool.query(
      `UPDATE users SET nom = ?, prenom = ?, email = ?, telephone = ?, adresse = ?
       WHERE id = ?`,
      [nom, prenom, email, telephone, adresse, req.userId]
    );
    
    const [users] = await global.pool.query(
      'SELECT id, nom, prenom, email, telephone, adresse, photo_url, type_user, created_at FROM users WHERE id = ?',
      [req.userId]
    );
    
    res.json({
      message: 'Profil mis à jour',
      user: users[0]
    });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({ message: 'Erreur lors de la mise à jour du profil' });
  }
});

router.post('/profile/upload-photo', authMiddleware, (req, res) => {
  const uploadSingle = upload.single('photo');
  
  uploadSingle(req, res, async (err) => {
    if (err instanceof multer.MulterError) {
      console.error('Multer error:', err);
      return res.status(400).json({ 
        message: `Erreur d'upload: ${err.message}` 
      });
    } else if (err) {
      console.error('Upload error:', err);
      return res.status(400).json({ 
        message: err.message 
      });
    }
    
    try {
      if (!req.file) {
        return res.status(400).json({ message: 'Aucun fichier fourni' });
      }
      
      console.log('File uploaded:', req.file.filename);
      
      const photoUrl = `/uploads/profiles/${req.file.filename}`;
      
      await global.pool.query(
        'UPDATE users SET photo_url = ? WHERE id = ?',
        [photoUrl, req.userId]
      );
      
      res.json({
        message: 'Photo mise à jour avec succès',
        photo_url: `${req.protocol}://${req.get('host')}${photoUrl}`
    });
    } catch (error) {
      console.error('Database error:', error);
      res.status(500).json({ 
        message: 'Erreur lors de la sauvegarde en base de données' 
      });
    }
  });
});

module.exports = router;