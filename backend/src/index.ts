import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { logger } from 'hono/logger';
import { serve } from '@hono/node-server';
import { Server } from 'socket.io';
import analytics from './routes/analytics';
import departments from './routes/departments';
import auth from './routes/auth';

const app = new Hono();

// Middleware
app.use(logger());
app.use(
  cors({
    origin: process.env.FRONTEND_URL || 'http://localhost:5173',
    credentials: true,
  })
);

// Health Check
app.get('/health', (c) => {
  return c.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
  });
});

// Root endpoint
app.get('/', (c) => {
  return c.json({
    name: 'Dashboard TH Segamat API',
    version: '1.0.0',
    status: 'running',
    documentation: '/api/docs',
  });
});

// API Routes
app.route('/api/v1/auth', auth);
app.route('/api/v1/analytics', analytics);
app.route('/api/v1/departments', departments);

// Error handling
app.onError((err, c) => {
  console.error(err);
  return c.json(
    {
      error: 'Internal Server Error',
      message: err.message,
    },
    500
  );
});

// 404 handler
app.notFound((c) => {
  return c.json(
    {
      error: 'Not Found',
      path: c.req.path,
    },
    404
  );
});

const PORT = Number(process.env.PORT) || 3000;
const HOST = process.env.HOST || '0.0.0.0';

// Serve the Hono app over Node's HTTP server, then attach Socket.io to it
const httpServer = serve({
  fetch: app.fetch,
  port: PORT,
  hostname: HOST,
});

const io = new Server(httpServer as any, {
  cors: {
    origin: process.env.FRONTEND_URL || 'http://localhost:5173',
    credentials: true,
  },
});

// WebSocket Events
io.on('connection', (socket) => {
  console.log(`User connected: ${socket.id}`);

  // Dashboard updates
  socket.on('dashboard:request', () => {
    socket.emit('dashboard:update', {
      timestamp: new Date(),
      departments: [],
    });
  });

  // Department updates
  socket.on('department:status_change', (data) => {
    io.emit('notification', {
      type: 'department_update',
      department: data.department,
      status: data.status,
    });
  });

  socket.on('disconnect', () => {
    console.log(`User disconnected: ${socket.id}`);
  });
});

console.log(`🚀 Server running on http://${HOST}:${PORT}`);
console.log(`📡 WebSocket server ready`);

export default app;
