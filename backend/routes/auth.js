const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key';

// Register
router.post('/register', async (req, res) => {
  try {
    const { nom, prenom, email, telephone, adresse, password, type_user } = req.body;
    
    const [existing] = await global.pool.query(
      'SELECT * FROM users WHERE email = ?',
      [email]
    );
    
    if (existing.length > 0) {
      return res.status(400).json({ message: 'Cet email est déjà utilisé' });
    }
    
    const password_hash = await bcrypt.hash(password, 10);
    
    const [result] = await global.pool.query(
      `INSERT INTO users (nom, prenom, email, telephone, adresse, password_hash, type_user)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [nom, prenom, email, telephone, adresse, password_hash, type_user || 'client']
    );
    
    const [user] = await global.pool.query(
      'SELECT id, nom, prenom, email, telephone, adresse, photo_url, type_user, created_at FROM users WHERE id = ?',
      [result.insertId]
    );
    
    const token = jwt.sign({ userId: user[0].id }, JWT_SECRET, { expiresIn: '30d' });
    
    res.status(201).json({
      message: 'Inscription réussie',
      token,
      user: user[0]
    });
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({ message: 'Erreur lors de l\'inscription' });
  }
});

// Login
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    
    const [users] = await global.pool.query(
      'SELECT * FROM users WHERE email = ?',
      [email]
    );
    
    if (users.length === 0) {
      return res.status(401).json({ message: 'Email ou mot de passe incorrect' });
    }
    
    const user = users[0];
    const isValid = await bcrypt.compare(password, user.password_hash);
    
    if (!isValid) {
      return res.status(401).json({ message: 'Email ou mot de passe incorrect' });
    }
    
    const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '30d' });
    delete user.password_hash;
    
    res.json({
      message: 'Connexion réussie',
      token,
      user
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ message: 'Erreur lors de la connexion' });
  }
});

// Logout
router.post('/logout', (req, res) => {
  res.json({ message: 'Déconnexion réussie' });
});

module.exports = router;