import { v4 as uuid } from 'uuid';

type RepairStatus = 'PENDING' | 'IN_PROGRESS' | 'DONE';

export interface Repair {
  id: string;
  title: string;
  status: RepairStatus;
  type?: string;
  customerId: string;
  technicianId?: string;
  parts?: any;
  comments?: any;
}

const repairs: Repair[] = [
  { id: 'r1', title: 'Changement écran', status: 'PENDING', type: 'Écran', customerId: 'cust-1', technicianId: 'tech-1' },
  { id: 'r2', title: 'Batterie iPhone', status: 'IN_PROGRESS', type: 'Batterie', customerId: 'cust-1', technicianId: 'tech-1' },
  { id: 'r3', title: 'Diagnostic carte mère', status: 'DONE', type: 'Carte mère', customerId: 'cust-1', technicianId: 'tech-1' },
];

export const RepairService = {
  list: async (filters: Partial<Repair>) => {
    return repairs.filter((r) => {
      if (filters.status && r.status !== filters.status) return false;
      if (filters.type && r.type !== filters.type) return false;
      return true;
    });
  },

  get: async (id: string) => repairs.find((r) => r.id === id),

  create: async (payload: Omit<Repair, 'id'>) => {
    const repair: Repair = { ...payload, id: uuid() };
    repairs.push(repair);
    return repair;
  },

  updateStatus: async (id: string, status: RepairStatus) => {
    const r = repairs.find((rep) => rep.id === id);
    if (!r) throw new Error('Not found');
    r.status = status;
    return r;
  },
};

