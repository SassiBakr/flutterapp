import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { v4 as uuid } from 'uuid';
import { AuthUser } from '../middleware/auth';

type Role = 'ADMIN' | 'TECH' | 'CUSTOMER';

interface User {
  id: string;
  email: string;
  password: string;
  role: Role;
  firstName?: string;
  lastName?: string;
}

const users: User[] = [
  {
    id: 'admin-1',
    email: 'admin@sav.test',
    password: bcrypt.hashSync('admin123', 8),
    role: 'ADMIN',
    firstName: 'Admin',
    lastName: 'SAV',
  },
  {
    id: 'tech-1',
    email: 'tech@sav.test',
    password: bcrypt.hashSync('tech123', 8),
    role: 'TECH',
    firstName: 'Tech',
    lastName: 'One',
  },
  {
    id: 'cust-1',
    email: 'client@sav.test',
    password: bcrypt.hashSync('client123', 8),
    role: 'CUSTOMER',
    firstName: 'Client',
    lastName: 'Demo',
  },
];

const signToken = (user: User) =>
  jwt.sign(
    { id: user.id, role: user.role, email: user.email } as AuthUser,
    process.env.JWT_SECRET || 'dev_secret',
    { expiresIn: '7d' },
  );

export const AuthService = {
  register: async (email: string, password: string): Promise<{ token: string }> => {
    const existing = users.find((u) => u.email === email);
    if (existing) throw new Error('User already exists');
    const user: User = {
      id: uuid(),
      email,
      password: bcrypt.hashSync(password, 8),
      role: 'CUSTOMER',
    };
    users.push(user);
    return { token: signToken(user) };
  },

  login: async (email: string, password: string) => {
    const user = users.find((u) => u.email === email);
    if (!user) throw new Error('User not found');
    const ok = bcrypt.compareSync(password, user.password);
    if (!ok) throw new Error('Invalid credentials');
    return { token: signToken(user) };
  },

  me: async (id: string) => {
    const user = users.find((u) => u.id === id);
    if (!user) throw new Error('User not found');
    return { id: user.id, email: user.email, role: user.role, firstName: user.firstName, lastName: user.lastName };
  },

  reset: async (email: string) => {
    const user = users.find((u) => u.email === email);
    if (!user) throw new Error('User not found');
    return { message: 'Reset link sent (demo)' };
  },
};

