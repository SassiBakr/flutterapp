// backend/server.js
const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const cors = require('cors');
const mysql = require('mysql2/promise');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST']
  }
});

// Middleware
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static('uploads'));

// Database connection pool
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'sav_database',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// Export pool for use in routes
global.pool = pool;

// Test database connection
pool.getConnection()
  .then(connection => {
    console.log('✅ Connected to MySQL database');
    connection.release();
  })
  .catch(err => {
    console.error('❌ Database connection error:', err);
  });

// Import routes
const authRoutes = require('./routes/auth');
const profileRoutes = require('./routes/profile');
const messagingRoutes = require('./routes/messaging');

// Use routes
app.use('/api/auth', authRoutes);
app.use('/api/profile', profileRoutes);
app.use('/api', messagingRoutes);

// Socket.IO for real-time messaging
io.on('connection', (socket) => {
  console.log('User connected:', socket.id);
  
  socket.on('join_conversation', (conversationId) => {
    socket.join(`conversation_${conversationId}`);
    console.log(`User joined conversation: ${conversationId}`);
  });
  
  socket.on('leave_conversation', (conversationId) => {
    socket.leave(`conversation_${conversationId}`);
    console.log(`User left conversation: ${conversationId}`);
  });
  
  socket.on('send_message', async (data) => {
    try {
      const { conversation_id, content, sender_id } = data;
      io.to(`conversation_${conversation_id}`).emit('new_message', {
        conversation_id,
        content,
        sender_id,
        created_at: new Date().toIso8601String(),
      });
    } catch (error) {
      console.error('Error sending message:', error);
    }
  });
  
  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
  });
});

// Route de test (ajoutez cette ligne avant "const PORT")
app.get('/', (req, res) => {
  res.json({ 
    message: 'Backend SAV API - Server is running!',
    status: 'OK',
    routes: {
      auth: '/api/auth/login, /api/auth/register',
      profile: '/api/profile',
      messaging: '/api/conversations, /api/messages'
    }
  });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
});