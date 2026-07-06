import React, { useEffect, useState } from 'react';
import DepartmentWidget from './DepartmentWidget';

const MainDashboard: React.FC = () => {
  const [departments, setDepartments] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [overview, setOverview] = useState<any>(null);
  const [refreshing, setRefreshing] = useState(false);
  const [lastUpdated, setLastUpdated] = useState<Date | null>(null);

  useEffect(() => {
    fetchDashboardData();
    // Real-time updates every 30 seconds
    const interval = setInterval(fetchDashboardData, 30000);
    return () => clearInterval(interval);
  }, []);

  const fetchDashboardData = async () => {
    setRefreshing(true);
    try {
      const response = await fetch('http://localhost:3000/api/v1/analytics/dashboard');
      const data = await response.json();
      setDepartments(data.departments);
      setOverview(data.overview);
      setLastUpdated(new Date());
      setLoading(false);
    } catch (error) {
      console.error('Error fetching dashboard:', error);
    } finally {
      setRefreshing(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-screen">
        <div className="text-xl text-gray-600">Loading Dashboard...</div>
      </div>
    );
  }

  return (
    <div className="p-6 bg-gray-50 min-h-screen">
      {/* Header */}
      <div className="mb-8 flex items-start justify-between">
        <div>
          <h1 className="text-4xl font-bold text-gray-900">Dashboard TH Segamat</h1>
          <p className="text-gray-600 mt-2">Operational Monitoring System</p>
        </div>
        <div className="flex items-center space-x-3">
          {lastUpdated && (
            <span className="text-gray-500 text-sm">
              Last updated: {lastUpdated.toLocaleTimeString()}
            </span>
          )}
          <button
            onClick={fetchDashboardData}
            disabled={refreshing}
            className="flex items-center space-x-2 bg-blue-600 hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed text-white font-medium px-4 py-2 rounded-lg shadow-sm transition-colors"
          >
            <span
              className={`inline-block w-4 h-4 border-2 border-white border-t-transparent rounded-full ${
                refreshing ? 'animate-spin' : ''
              }`}
            ></span>
            <span>{refreshing ? 'Refreshing...' : 'Refresh'}</span>
          </button>
        </div>
      </div>

      {/* Overview Cards */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
        <OverviewCard
          title="Total Jamaah"
          value={overview?.totalJamaah || 0}
          icon="👥"
          color="blue"
        />
        <OverviewCard
          title="Total Budget"
          value={`RM ${(overview?.totalBudget / 1000000).toFixed(1)}M`}
          icon="💰"
          color="green"
        />
        <OverviewCard
          title="Active Campaigns"
          value={overview?.totalCampaigns || 0}
          icon="📢"
          color="purple"
        />
        <OverviewCard
          title="Tasks Completed"
          value={overview?.totalTasksCompleted || 0}
          icon="✅"
          color="orange"
        />
      </div>

      {/* Department Widgets */}
      <div className="grid grid-cols-1 lg:grid-cols-2 xl:grid-cols-3 gap-6 mb-8">
        {departments.map((dept) => (
          <DepartmentWidget key={dept.id} department={dept} />
        ))}
      </div>

      {/* Recent Activity */}
      <div className="bg-white rounded-lg shadow-md p-6">
        <h2 className="text-2xl font-bold text-gray-900 mb-4">Recent Activity</h2>
        <div className="space-y-4">
          <ActivityItem message="New jamaah registered - ID: JMH-2024-1234" />
          <ActivityItem message="Budget approval completed for Finance Department" />
          <ActivityItem message="Marketing campaign launched" />
          <ActivityItem message="Incident report filed - Operasi Harian" />
        </div>
      </div>
    </div>
  );
};

interface OverviewCardProps {
  title: string;
  value: string | number;
  icon: string;
  color: string;
}

const OverviewCard: React.FC<OverviewCardProps> = ({ title, value, icon, color }) => {
  const colorClasses = {
    blue: 'bg-blue-50 border-blue-200',
    green: 'bg-green-50 border-green-200',
    purple: 'bg-purple-50 border-purple-200',
    orange: 'bg-orange-50 border-orange-200',
  };

  return (
    <div className={`${colorClasses[color as keyof typeof colorClasses]} border rounded-lg p-6`}>
      <div className="flex items-center justify-between">
        <div>
          <p className="text-gray-600 text-sm font-medium">{title}</p>
          <p className="text-3xl font-bold text-gray-900 mt-2">{value}</p>
        </div>
        <div className="text-4xl">{icon}</div>
      </div>
    </div>
  );
};

interface ActivityItemProps {
  message: string;
}

const ActivityItem: React.FC<ActivityItemProps> = ({ message }) => (
  <div className="flex items-start space-x-3 pb-3 border-b last:border-b-0">
    <div className="flex-shrink-0 w-2 h-2 bg-blue-500 rounded-full mt-2"></div>
    <p className="text-gray-700">{message}</p>
    <span className="ml-auto text-gray-400 text-sm">now</span>
  </div>
);

export default MainDashboard;
