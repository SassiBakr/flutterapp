const bcrypt = require('bcrypt');
const mysql = require('mysql2/promise');
require('dotenv').config();

async function createTechnicien() {
  try {
    // Connexion à la base de données
    const connection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '',
      database: process.env.DB_NAME || 'sav_bd',
    });

    console.log('✅ Connecté à la base de données');

    // Hash du mot de passe
    const password = 'password123';
    const password_hash = await bcrypt.hash(password, 10);

    console.log('📝 Hash généré:', password_hash);

    // Insertion du technicien
    const [result] = await connection.query(
      `INSERT INTO users (nom, prenom, email, telephone, adresse, password_hash, type_user)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      ['Martin', 'Jean', 'technicien@test.com', '+216 20 111 222', 'Tunis, Tunisie', password_hash, 'technicien']
    );

    console.log('✅ Technicien créé avec succès! ID:', result.insertId);
    console.log('📧 Email: technicien@test.com');
    console.log('🔑 Mot de passe: password123');

    await connection.end();
  } catch (error) {
    console.error('❌ Erreur:', error.message);
  }
}

createTechnicien();