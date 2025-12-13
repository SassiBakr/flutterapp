import express from 'express';
import http from 'http';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import { Server } from 'socket.io';

import authRoutes from './routes/auth';
import repairRoutes from './routes/repairs';
import offerRoutes from './routes/offers';
import chatRoutes from './routes/chat';
import statsRoutes from './routes/stats';
import fileRoutes from './routes/files';
import chatGateway from './websocket/chatGateway';

const app = express();
app.use(cors());
app.use(helmet());
app.use(express.json({ limit: '10mb' }));
app.use(morgan('dev'));

app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/repairs', repairRoutes);
app.use('/api/v1/offers', offerRoutes);
app.use('/api/v1/repairs', chatRoutes);
app.use('/api/v1/stats', statsRoutes);
app.use('/api/v1/files', fileRoutes);

app.get('/api/v1/health', (_, res) => res.json({ status: 'ok' }));

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: '*' } });
chatGateway(io);

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`API ready on http://localhost:${PORT}`);
});

