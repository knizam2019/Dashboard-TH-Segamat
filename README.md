# Dashboard TH Segamat - Operational Monitoring System

> **Production-grade operational dashboard** monitoring 5 departments (Administration, Hajj, Finance, Marketing, Daily Operations) with real-time insights, AI-assisted planning, and automated QA.

Built with **gstack methodology** + modern full-stack engineering.

## 🎯 Overview

**Dashboard TH Segamat** adalah sistem monitoring operasi terintegrasi untuk Tabung Haji Segamat dengan:

- 📊 **Real-time Dashboard** - Monitoring 5 departemen secara real-time
- 👥 **Department Operations** - Pentadbiran, Haji, Kewangan, Pemasaran, Operasi Harian
- 📈 **Analytics & Reporting** - Advanced analytics dengan export functionality
- 🔐 **Enterprise Security** - Role-based access, audit logging, compliance tracking
- ⚡ **Scalable Architecture** - Built with Bun, TypeScript, PostgreSQL
- 🤖 **AI-Assisted Workflow** - gstack skills integration untuk planning & optimization

## 🏗️ Tech Stack

| Layer | Technology |
|-------|-----------|
| **Runtime** | Bun v1.0+ |
| **Language** | TypeScript |
| **Frontend** | React 18 + Vite + TailwindCSS |
| **Backend** | Hono (lightweight, fast) |
| **Database** | PostgreSQL + Prisma ORM |
| **Real-time** | Socket.IO v4 |
| **Auth** | JWT + bcrypt |
| **API** | RESTful + WebSocket |
| **Testing** | Bun test + Vitest |
| **Deployment** | Docker + Docker Compose |

## 📦 Project Structure

```
Dashboard-TH-Segamat/
├── .github/
│   ├── workflows/
│   │   ├── ci-cd.yml
│   │   ├── security-audit.yml
│   │   └── deploy.yml
│   └── CLAUDE.md (gstack integration)
│
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   │   ├── Dashboard/
│   │   │   ├── Departments/
│   │   │   ├── Analytics/
│   │   │   └── Common/
│   │   ├── pages/
│   │   ├── hooks/
│   │   ├── services/
│   │   └── App.tsx
│   ├── vite.config.ts
│   └── package.json
│
├── backend/
│   ├── src/
│   │   ├── index.ts (main server)
│   │   ├── routes/
│   │   │   ├── auth.ts
│   │   │   ├── departments/
│   │   │   ├── analytics.ts
│   │   │   └── admin.ts
│   │   ├── middleware/
│   │   ├── controllers/
│   │   ├── services/
│   │   └── utils/
│   ├── tsconfig.json
│   └── package.json
│
├── database/
│   ├── schema.sql (initial schema)
│   ├── migrations/
│   ├── seeders/
│   └── prisma/
│       └── schema.prisma
│
├── docker-compose.yml
├── .env.example
├── CLAUDE.md (gstack skills)
├── ARCHITECTURE.md
├── CONTRIBUTING.md
└── LICENSE (MIT)
```

## 🚀 Quick Start

### Prerequisites
- **Bun** v1.0+ ([install](https://bun.sh))
- **Docker & Docker Compose**
- **Node.js** v18+ (for Windows compatibility)
- **PostgreSQL** v14+ (or use Docker)

### Installation

```bash
# 1. Clone repository
git clone https://github.com/knizam2019/Dashboard-TH-Segamat.git
cd Dashboard-TH-Segamat

# 2. Setup environment
cp .env.example .env
# Edit .env with your settings

# 3. Start with Docker
docker-compose up -d

# 4. Initialize database
docker-compose exec backend bun run db:migrate
docker-compose exec backend bun run db:seed

# 5. Access dashboard
# Frontend: http://localhost:5173
# API: http://localhost:3000
# WebSocket: ws://localhost:3000
```

### Development

```bash
# Terminal 1 - Frontend
cd frontend
bun install
bun run dev

# Terminal 2 - Backend
cd backend
bun install
bun run dev

# Terminal 3 - Database (optional, if running locally)
# Make sure PostgreSQL is running
```

## 🔐 Default Credentials

```
Email:    admin@segamat.my
Password: admin@2024!
Role:     Administrator
```

⚠️ **IMPORTANT:** Change password on first login in production!

## 📊 Departemen yang Dimonitor

### 1. **Pentadbiran (Administration)**
- Staff management
- Document tracking
- Compliance checklist
- Meeting schedules
- Policy updates

### 2. **Haji (Hajj Operations)**
- Jamaah registration
- Health status monitoring
- Flight schedules
- Accommodation management
- Emergency alerts

### 3. **Kewangan (Finance)**
- Budget allocation
- Expense tracking
- Revenue reports
- Cash flow analysis
- Financial compliance

### 4. **Pemasaran (Marketing)**
- Campaign tracking
- Lead management
- Performance metrics
- ROI analysis
- Social media monitoring

### 5. **Operasi Harian (Daily Operations)**
- Task assignments
- Team availability
- Incident reports
- Service KPIs
- Quality metrics

## 🔧 Core Features

### Authentication & Authorization
- JWT-based authentication
- Role-based access control (RBAC)
- Multi-level permissions
- Audit trail for all actions

### Real-time Monitoring
- WebSocket live updates
- Dashboard refresh (auto/manual)
- Alert notifications
- Status indicators

### Analytics & Reporting
- Custom reports builder
- Export (PDF, Excel, CSV)
- Data visualization (charts, graphs)
- Trend analysis

### Admin Features
- User management
- Department configuration
- System settings
- Backup & recovery

### Integration
- REST API endpoints
- WebSocket events
- Webhook support
- Third-party integrations

## 📚 API Documentation

### Authentication
```bash
POST /api/auth/login
POST /api/auth/logout
POST /api/auth/refresh
```

### Departments
```bash
GET    /api/departments
GET    /api/departments/:id
POST   /api/departments/:id/status
PATCH  /api/departments/:id/config
```

### Analytics
```bash
GET    /api/analytics/dashboard
GET    /api/analytics/departments/:id
GET    /api/analytics/reports/:type
POST   /api/analytics/export
```

See [API_DOCUMENTATION.md](docs/API_DOCUMENTATION.md) for full details.

## 🧪 Testing

```bash
# Run all tests
bun run test

# Run with coverage
bun run test:coverage

# Run specific test
bun run test dashboard.test.ts

# Watch mode
bun run test:watch
```

## 🚢 Deployment

### Docker
```bash
# Build images
docker-compose build

# Start services
docker-compose up -d

# View logs
docker-compose logs -f backend
```

### Production Checklist
- [ ] Environment variables configured
- [ ] SSL/TLS certificates installed
- [ ] Database backups enabled
- [ ] Monitoring setup (Sentry, New Relic)
- [ ] CI/CD pipeline configured
- [ ] Security audit completed

## 📖 Documentation

| Document | Purpose |
|----------|---------|
| [ARCHITECTURE.md](ARCHITECTURE.md) | System design & decisions |
| [API_DOCUMENTATION.md](docs/API_DOCUMENTATION.md) | REST API reference |
| [DATABASE.md](docs/DATABASE.md) | Database schema & migrations |
| [DEPLOYMENT.md](docs/DEPLOYMENT.md) | Production deployment guide |
| [SECURITY.md](docs/SECURITY.md) | Security best practices |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Developer guidelines |

## 🤖 gstack Integration

This project uses **gstack methodology** for AI-assisted development:

```bash
# Available gstack skills
/office-hours         # Product interrogation & planning
/plan-ceo-review      # Strategy & scope review
/plan-eng-review      # Architecture & technical design
/review              # Code review & quality gates
/qa                  # Automated QA & bug fixing
/ship                # Release management
/cso                 # Security audit
/retro               # Engineering retrospectives
```

See [CLAUDE.md](CLAUDE.md) for gstack configuration.

## 📊 Metrics & KPIs

### System Health
- **Uptime:** Target 99.9%
- **Response Time:** < 200ms (p95)
- **Error Rate:** < 0.1%
- **Database Connections:** Pooled to 20

### Application
- **Active Users:** Real-time counter
- **API Requests:** Monitored per endpoint
- **Data Freshness:** < 5 seconds
- **Concurrent Connections:** WebSocket tracking

## 🐛 Bug Reports & Features

Found a bug? Have a feature request?

- 🐛 **Bug Report:** [Create Issue](https://github.com/knizam2019/Dashboard-TH-Segamat/issues/new?template=bug_report.md)
- ✨ **Feature Request:** [Create Issue](https://github.com/knizam2019/Dashboard-TH-Segamat/issues/new?template=feature_request.md)
- 💬 **Discussion:** [Start Discussion](https://github.com/knizam2019/Dashboard-TH-Segamat/discussions)

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history.

## 📄 License

MIT License - See [LICENSE](LICENSE) for details.

---

**Built for Tabung Haji Segamat | Operational Excellence through Technology**

Questions? Contact: support@segamat.my | Issues: GitHub Issues
