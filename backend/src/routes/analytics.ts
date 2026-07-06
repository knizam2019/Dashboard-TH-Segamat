import { Hono } from 'hono';

const analytics = new Hono();

// Dashboard overview
analytics.get('/dashboard', (c) => {
  return c.json({
    timestamp: new Date(),
    overview: {
      totalJamaah: 2500,
      totalBudget: 5000000,
      totalCampaigns: 12,
      totalTasksCompleted: 450,
    },
    departments: [
      {
        id: 'dept-1',
        name: 'Pentadbiran',
        status: 'active',
        metrics: {
          taskCompletion: 85,
          complianceRate: 95,
        },
      },
      {
        id: 'dept-2',
        name: 'Haji',
        status: 'active',
        metrics: {
          jamaahRegistered: 2500,
          healthCleared: 2300,
          departed: 1200,
        },
      },
      {
        id: 'dept-3',
        name: 'Kewangan',
        status: 'active',
        metrics: {
          totalBudget: 63012,
          totalSpent: 9833.29,
          remaining: 53178.71,
          utilization: 15.6,
        },
      },
      {
        id: 'dept-4',
        name: 'Pemasaran',
        status: 'active',
        metrics: {
          activeLeads: 450,
          conversionRate: 35,
          roi: 250,
        },
      },
      {
        id: 'dept-5',
        name: 'Operasi Harian',
        status: 'active',
        metrics: {
          taskCompletion: 78,
          incidentResolution: 95,
          teamAvailability: 92,
        },
      },
    ],
    recentActivity: [
      { timestamp: new Date(), message: 'New jamaah registered' },
      { timestamp: new Date(), message: 'Budget approved' },
      { timestamp: new Date(), message: 'Campaign launched' },
    ],
  });
});

// Department analytics
analytics.get('/departments/:id', (c) => {
  const id = c.req.param('id');
  return c.json({
    departmentId: id,
    period: 'current_month',
    kpis: [
      { name: 'Active Tasks', value: 15, target: 20 },
      { name: 'Completion Rate', value: 85, target: 90 },
      { name: 'Task On-Time', value: 92, target: 95 },
    ],
    charts: {
      taskTrend: [],
      performanceByWeek: [],
      staffUtilization: [],
    },
  });
});

// Export report
analytics.post('/export', async (c) => {
  const body = await c.req.json();
  return c.json({
    message: 'Report generation started',
    reportId: 'rpt-123',
    format: body.format || 'pdf',
    downloadUrl: '/api/v1/analytics/export/rpt-123/download',
  });
});

export default analytics;
