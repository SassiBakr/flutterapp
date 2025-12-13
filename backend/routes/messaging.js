const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/auth');

router.get('/conversations', authMiddleware, async (req, res) => {
  try {
    const [conversations] = await global.pool.query(
      `SELECT 
        c.id,
        c.client_id,
        c.technicien_id,
        CONCAT(u.prenom, ' ', u.nom) as technicien_name,
        u.photo_url as technicien_photo,
        (SELECT COUNT(*) FROM messages WHERE conversation_id = c.id AND is_read = 0 AND sender_id != ?) as unread_count
       FROM conversations c
       JOIN users u ON (c.technicien_id = u.id)
       WHERE c.client_id = ?
       ORDER BY c.created_at DESC`,
      [req.userId, req.userId]
    );
    
    for (let conv of conversations) {
      const [lastMsg] = await global.pool.query(
        `SELECT * FROM messages WHERE conversation_id = ? ORDER BY created_at DESC LIMIT 1`,
        [conv.id]
      );
      conv.last_message = lastMsg[0] || null;
    }
    
    res.json({ conversations });
  } catch (error) {
    console.error('Get conversations error:', error);
    res.status(500).json({ message: 'Erreur lors de la récupération des conversations' });
  }
});

router.get('/messages/:conversationId', authMiddleware, async (req, res) => {
  try {
    const { conversationId } = req.params;
    
    const [messages] = await global.pool.query(
      `SELECT m.*, CONCAT(u.prenom, ' ', u.nom) as sender_name, u.photo_url as sender_photo
       FROM messages m
       JOIN users u ON m.sender_id = u.id
       WHERE m.conversation_id = ?
       ORDER BY m.created_at ASC`,
      [conversationId]
    );
    
    await global.pool.query(
      'UPDATE messages SET is_read = 1 WHERE conversation_id = ? AND sender_id != ?',
      [conversationId, req.userId]
    );
    
    res.json({ messages });
  } catch (error) {
    console.error('Get messages error:', error);
    res.status(500).json({ message: 'Erreur lors de la récupération des messages' });
  }
});

router.post('/messages/send', authMiddleware, async (req, res) => {
  try {
    const { conversation_id, content } = req.body;
    
    const [result] = await global.pool.query(
      'INSERT INTO messages (conversation_id, sender_id, content) VALUES (?, ?, ?)',
      [conversation_id, req.userId, content]
    );
    
    const [messages] = await global.pool.query(
      'SELECT * FROM messages WHERE id = ?',
      [result.insertId]
    );
    
    res.json({
      message: 'Message envoyé',
      message: messages[0]
    });
  } catch (error) {
    console.error('Send message error:', error);
    res.status(500).json({ message: 'Erreur lors de l\'envoi du message' });
  }
});

module.exports = router;