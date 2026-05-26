# Dashboard TH Segamat - Implementation Guide

## 📋 Project Overview

Dashboard TH Segamat adalah sistem monitoring operasional terintegrasi untuk 5 departemen utama:
- **Pentadbiran** (Administration)
- **Haji** (Hajj Operations)
- **Kewangan** (Finance)
- **Pemasaran** (Marketing)
- **Operasi Harian** (Daily Operations)

## 🚀 Quick Start

### 1. Prerequisites
```bash
# Install required tools
- Docker & Docker Compose
- Bun v1.0+
- Node.js v18+
- PostgreSQL Client (optional)
```

### 2. Environment Setup
```bash
# Copy environment template
cp .env.example .env

# Edit .env with your values
nano .env
```

### 3. Start Services
```bash
# Start all services with Docker Compose
docker-compose up -d

# Check logs
docker-compose logs -f backend

# Access services
- Frontend: http://localhost:5173
- Backend API: http://localhost:3000
- pgAdmin: http://localhost:5050
```

### 4. Database Setup
```bash
# Connect to pgAdmin
# Email: admin@segamat.my
# Password: admin_password

# Or via psql
psql -U dashboard_user -d dashboard_th_segamat -h localhost
```

### 5. Default Credentials
```
Email:    admin@segamat.my
Password: admin@2024!
Role:     Administrator
```

## 📊 Database Schema

### Core Tables (50+)

#### Authentication
- `users` - User accounts & profiles
- `roles` - Role definitions
- `permissions` - Permission sets
- `role_permissions` - Role-permission mapping

#### Departments
- `departments` - Department master
- `department_users` - User-department assignments

#### Pentadbiran (Administration)
- `admin_tasks` - Administrative tasks
- `compliance_items` - Compliance tracking
- `documents` - Document management

#### Haji (Hajj Operations)
- `jamaah` - Pilgrims registry
- `flight_bookings` - Flight information
- `accommodations` - Hotel information
- `health_records` - Medical records

#### Kewangan (Finance)
- `budgets` - Budget allocation
- `expenses` - Expense tracking
- `transactions` - Financial transactions
- `financial_reports` - Monthly reports

#### Pemasaran (Marketing)
- `campaigns` - Marketing campaigns
- `leads` - Lead management
- `campaign_metrics` - Performance metrics
- `social_media` - Social media tracking

#### Operasi Harian (Daily Operations)
- `daily_tasks` - Daily assignments
- `team_availability` - Staff availability
- `incidents` - Incident tracking
- `daily_kpis` - Key performance indicators

#### Logging & Notifications
- `notifications` - User notifications
- `activity_logs` - Audit trail

## 🔌 API Endpoints

### Authentication
```
POST   /api/v1/auth/login
POST   /api/v1/auth/logout
POST   /api/v1/auth/refresh
GET    /api/v1/auth/profile
```

### Departments
```
GET    /api/v1/departments
GET    /api/v1/departments/:id
PATCH  /api/v1/departments/:id
```

### Analytics
```
GET    /api/v1/analytics/dashboard
GET    /api/v1/analytics/departments/:id
GET    /api/v1/analytics/reports/:type
POST   /api/v1/analytics/export
```

## 🎨 Frontend Components

### Dashboard Views
- **MainDashboard** - Overview of all departments
- **DepartmentWidget** - Individual department status
- **Analytics** - Advanced analytics & reporting
- **Administration** - Admin panel

### Features
- Real-time updates via WebSocket
- Responsive design (Mobile, Tablet, Desktop)
- Dark/Light mode support
- Multi-language support (EN, BM)
- Export functionality (PDF, Excel, CSV)

## 🔒 Security

### Authentication
- JWT tokens with 24-hour expiration
- Bcrypt password hashing (12 rounds)
- Refresh token mechanism
- Session management via Redis

### Authorization
- Role-based access control (RBAC)
- Attribute-based access control (ABAC)
- Resource-level permissions
- Department-scoped access

### Data Protection
- SQL injection prevention
- CSRF token validation
- XSS protection
- Rate limiting (100 req/min for normal users)
- Audit logging for all actions

## 📈 Performance Optimization

### Database
- Indexed queries for fast lookups
- Connection pooling (20 connections)
- Caching with Redis
- Materialized views for analytics

### API
- Response compression
- Request debouncing
- Pagination for large datasets
- WebSocket for real-time updates

### Frontend
- Code splitting & lazy loading
- Image optimization
- CSS minification
- JavaScript bundling

## 🧪 Testing

### Unit Tests
```bash
bun run test:unit
```

### Integration Tests
```bash
bun run test:integration
```

### E2E Tests
```bash
bun run test:e2e
```

## 📚 Documentation

- [API Documentation](docs/API_DOCUMENTATION.md)
- [Database Schema](docs/DATABASE.md)
- [Deployment Guide](docs/DEPLOYMENT.md)
- [Security Guide](docs/SECURITY.md)
- [Contributing Guide](CONTRIBUTING.md)

## 🚢 Deployment

### Development
```bash
docker-compose up -d
```

### Staging
```bash
docker-compose -f docker-compose.staging.yml up -d
```

### Production
```bash
docker-compose -f docker-compose.prod.yml up -d
```

## 📊 Monitoring

- **Sentry** - Error tracking
- **Datadog** - Infrastructure monitoring
- **Prometheus** - Metrics collection
- **Grafana** - Visualization

## 🆘 Troubleshooting

### Database Connection Failed
```bash
# Check PostgreSQL is running
docker-compose ps postgres

# View logs
docker-compose logs postgres
```

### Backend Not Starting
```bash
# Check dependencies
bun install

# Rebuild image
docker-compose build backend --no-cache
```

### Frontend Not Loading
```bash
# Clear cache
rm -rf frontend/node_modules frontend/.vite

# Reinstall
bun install
```

## 📞 Support

- Issues: GitHub Issues
- Email: support@segamat.my
- Slack: #dashboard-support

## 📝 License

MIT License - See LICENSE file
