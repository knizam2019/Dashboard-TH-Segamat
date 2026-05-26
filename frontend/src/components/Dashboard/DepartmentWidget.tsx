import React from 'react';

interface Department {
  id: string;
  name: string;
  status: string;
  metrics: Record<string, any>;
}

interface Props {
  department: Department;
}

const DepartmentWidget: React.FC<Props> = ({ department }) => {
  const getStatusColor = (status: string) => {
    switch (status) {
      case 'active':
        return 'text-green-600';
      case 'warning':
        return 'text-yellow-600';
      case 'critical':
        return 'text-red-600';
      default:
        return 'text-gray-600';
    }
  };

  const getMetricDisplay = (name: string, value: any) => {
    if (typeof value === 'number') {
      return value > 100 ? `${value.toLocaleString()}` : `${value}%`;
    }
    return value;
  };

  return (
    <div className="bg-white rounded-lg shadow-md hover:shadow-lg transition-shadow overflow-hidden">
      {/* Header */}
      <div className="bg-gradient-to-r from-blue-500 to-blue-600 px-6 py-4 text-white">
        <div className="flex justify-between items-start">
          <div>
            <h3 className="text-lg font-bold">{department.name}</h3>
            <p className="text-blue-100 text-sm mt-1">Department Overview</p>
          </div>
          <div className={`text-sm font-semibold px-3 py-1 rounded-full bg-white bg-opacity-20 ${getStatusColor(department.status)}`}>
            {department.status.charAt(0).toUpperCase() + department.status.slice(1)}
          </div>
        </div>
      </div>

      {/* Metrics Grid */}
      <div className="p-6">
        <div className="grid grid-cols-2 gap-4">
          {Object.entries(department.metrics).map(([key, value]) => (
            <div key={key} className="bg-gray-50 rounded-lg p-4">
              <p className="text-gray-600 text-sm font-medium mb-2">
                {key.replace(/([A-Z])/g, ' $1').trim()}
              </p>
              <p className="text-2xl font-bold text-gray-900">
                {getMetricDisplay(key, value)}
              </p>
              {typeof value === 'number' && value > 100 && (
                <div className="mt-2 bg-gray-200 rounded-full h-2">
                  <div
                    className="bg-blue-500 h-2 rounded-full"
                    style={{ width: `${Math.min(value, 100)}%` }}
                  ></div>
                </div>
              )}
            </div>
          ))}
        </div>
      </div>

      {/* Footer */}
      <div className="bg-gray-50 px-6 py-4 border-t">
        <button className="w-full text-blue-600 hover:text-blue-700 font-semibold text-sm transition-colors">
          View Details →
        </button>
      </div>
    </div>
  );
};

export default DepartmentWidget;
