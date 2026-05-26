import { Hono } from 'hono';

const departments = new Hono();

// Get all departments
departments.get('/', (c) => {
  return c.json([
    {
      id: 'dept-1',
      name: 'Pentadbiran',
      code: 'ADM',
      status: 'active',
      staffCount: 12,
      activeTasks: 8,
      openIncidents: 2,
      lastUpdated: new Date(),
    },
    {
      id: 'dept-2',
      name: 'Haji',
      code: 'HAJ',
      status: 'active',
      staffCount: 25,
      activeTasks: 15,
      openIncidents: 1,
      lastUpdated: new Date(),
    },
    {
      id: 'dept-3',
      name: 'Kewangan',
      code: 'FIN',
      status: 'active',
      staffCount: 10,
      activeTasks: 5,
      openIncidents: 0,
      lastUpdated: new Date(),
    },
    {
      id: 'dept-4',
      name: 'Pemasaran',
      code: 'MKT',
      status: 'active',
      staffCount: 8,
      activeTasks: 12,
      openIncidents: 0,
      lastUpdated: new Date(),
    },
    {
      id: 'dept-5',
      name: 'Operasi Harian',
      code: 'OPS',
      status: 'active',
      staffCount: 20,
      activeTasks: 30,
      openIncidents: 3,
      lastUpdated: new Date(),
    },
  ]);
});

// Get department by ID
departments.get('/:id', (c) => {
  const id = c.req.param('id');
  return c.json({
    id,
    name: 'Department Name',
    code: 'DPT',
    status: 'active',
    staffCount: 15,
    activeTasks: 10,
    openIncidents: 2,
    metrics: {
      completionRate: 85,
      taskOnTime: 90,
      incidentResolution: 95,
    },
  });
});

// Update department
departments.patch('/:id', async (c) => {
  const id = c.req.param('id');
  const data = await c.req.json();
  return c.json({
    message: 'Department updated',
    id,
    data,
  });
});

export default departments;
