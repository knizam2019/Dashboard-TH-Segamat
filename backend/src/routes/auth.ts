import { Hono } from 'hono';
import { sign, verify } from 'hono/jwt';

const auth = new Hono();

// Login endpoint
auth.post('/login', async (c) => {
  const { email, password } = await c.req.json();

  // TODO: Validate against database
  if (!email || !password) {
    return c.json({ error: 'Email and password required' }, 400);
  }

  // Mock JWT token
  const token = await sign(
    {
      id: 'user-123',
      email,
      role: 'admin',
      exp: Math.floor(Date.now() / 1000) + 86400, // 24 hours
    },
    process.env.JWT_SECRET || 'secret'
  );

  return c.json({
    token,
    user: {
      id: 'user-123',
      email,
      role: 'admin',
      fullName: 'Admin User',
    },
  });
});

// Logout endpoint
auth.post('/logout', (c) => {
  return c.json({ message: 'Logged out successfully' });
});

// Refresh token
auth.post('/refresh', async (c) => {
  const token = await sign(
    {
      id: 'user-123',
      email: 'admin@segamat.my',
      role: 'admin',
      exp: Math.floor(Date.now() / 1000) + 86400,
    },
    process.env.JWT_SECRET || 'secret'
  );

  return c.json({ token });
});

// Get current user profile
auth.get('/profile', (c) => {
  return c.json({
    id: 'user-123',
    email: 'admin@segamat.my',
    fullName: 'Admin User',
    role: 'admin',
    department: 'Pentadbiran',
    avatar: 'https://ui-avatars.com/api/?name=Admin+User',
  });
});

export default auth;
