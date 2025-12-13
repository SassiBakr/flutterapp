import { v4 as uuid } from 'uuid';

export interface ChatMessage {
  id: string;
  repairId: string;
  senderId: string;
  body: string;
  createdAt: string;
}

const messages: ChatMessage[] = [];

export const ChatService = {
  list: async (repairId: string) => messages.filter((m) => m.repairId === repairId),
  post: async (repairId: string, senderId: string, body: string) => {
    const msg: ChatMessage = {
      id: uuid(),
      repairId,
      senderId,
      body,
      createdAt: new Date().toISOString(),
    };
    messages.push(msg);
    return msg;
  },
};

