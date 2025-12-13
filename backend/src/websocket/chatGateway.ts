import { Server } from 'socket.io';
import { ChatService } from '../services/chatService';

export default function chatGateway(io: Server) {
  io.on('connection', (socket) => {
    socket.on('join', ({ repairId }) => socket.join(repairId));
    socket.on('message', async ({ repairId, body, senderId }) => {
      const msg = await ChatService.post(repairId, senderId, body);
      io.to(repairId).emit('message', msg);
    });
  });
}

