-- Dashboard TH Segamat - Complete Database Schema
-- PostgreSQL v14+

-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- ============================================================================
-- Authentication & Authorization
-- ============================================================================

CREATE TABLE IF NOT EXISTS roles (
  id SERIAL PRIMARY KEY,
  name VARCHAR(50) UNIQUE NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO roles (name, description) VALUES
  ('admin', 'System Administrator'),
  ('manager', 'Department Manager'),
  ('staff', 'Regular Staff'),
  ('viewer', 'Read-only Access')
ON CONFLICT (name) DO NOTHING;

CREATE TABLE IF NOT EXISTS permissions (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) UNIQUE NOT NULL,
  resource VARCHAR(50) NOT NULL,
  action VARCHAR(50) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS role_permissions (
  role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  permission_id INTEGER NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  avatar_url TEXT,
  role_id INTEGER NOT NULL REFERENCES roles(id),
  status VARCHAR(20) DEFAULT 'active', -- active, inactive, suspended
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_by UUID REFERENCES users(id),
  deleted_at TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role_id ON users(role_id);
CREATE INDEX idx_users_status ON users(status);

-- ============================================================================
-- Departments
-- ============================================================================

CREATE TABLE IF NOT EXISTS departments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(100) NOT NULL,
  code VARCHAR(20) UNIQUE NOT NULL,
  description TEXT,
  status VARCHAR(20) DEFAULT 'active', -- active, inactive
  manager_id UUID REFERENCES users(id),
  budget_allocated DECIMAL(15, 2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO departments (name, code, description, status) VALUES
  ('Pentadbiran', 'ADM', 'Administration Department', 'active'),
  ('Haji', 'HAJ', 'Hajj Operations', 'active'),
  ('Kewangan', 'FIN', 'Finance Department', 'active'),
  ('Pemasaran', 'MKT', 'Marketing Department', 'active'),
  ('Operasi Harian', 'OPS', 'Daily Operations', 'active')
ON CONFLICT (code) DO NOTHING;

CREATE INDEX idx_departments_code ON departments(code);
CREATE INDEX idx_departments_status ON departments(status);

CREATE TABLE IF NOT EXISTS department_users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role VARCHAR(50) NOT NULL,
  joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(department_id, user_id)
);

CREATE INDEX idx_department_users_dept ON department_users(department_id);
CREATE INDEX idx_department_users_user ON department_users(user_id);

-- ============================================================================
-- Pentadbiran (Administration)
-- ============================================================================

CREATE TABLE IF NOT EXISTS admin_tasks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  status VARCHAR(20) DEFAULT 'pending', -- pending, in_progress, completed, cancelled
  priority VARCHAR(20) DEFAULT 'medium', -- low, medium, high, critical
  assigned_to UUID REFERENCES users(id),
  due_date DATE,
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP
);

CREATE INDEX idx_admin_tasks_dept ON admin_tasks(department_id);
CREATE INDEX idx_admin_tasks_status ON admin_tasks(status);
CREATE INDEX idx_admin_tasks_assigned ON admin_tasks(assigned_to);

CREATE TABLE IF NOT EXISTS compliance_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id),
  name VARCHAR(255) NOT NULL,
  requirement_type VARCHAR(100),
  status VARCHAR(20) DEFAULT 'pending', -- pending, compliant, non_compliant, exempted
  last_checked TIMESTAMP,
  next_review_date DATE,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_compliance_dept ON compliance_items(department_id);
CREATE INDEX idx_compliance_status ON compliance_items(status);

CREATE TABLE IF NOT EXISTS documents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id),
  name VARCHAR(255) NOT NULL,
  file_path TEXT NOT NULL,
  file_type VARCHAR(50),
  file_size BIGINT,
  category VARCHAR(100),
  upload_by UUID NOT NULL REFERENCES users(id),
  version INTEGER DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_documents_dept ON documents(department_id);
CREATE INDEX idx_documents_category ON documents(category);

-- ============================================================================
-- Haji (Hajj Operations)
-- ============================================================================

CREATE TABLE IF NOT EXISTS jamaah (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  registration_number VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(20),
  nric VARCHAR(20) UNIQUE,
  date_of_birth DATE,
  gender VARCHAR(10),
  nationality VARCHAR(50),
  passport_number VARCHAR(50),
  passport_expiry DATE,
  status VARCHAR(30) DEFAULT 'registered', -- registered, approved, departed, completed, cancelled
  health_status VARCHAR(20) DEFAULT 'pending', -- pending, cleared, restricted, not_cleared
  vaccination_status VARCHAR(20) DEFAULT 'pending',
  group_id VARCHAR(50),
  contact_person VARCHAR(255),
  contact_person_phone VARCHAR(20),
  special_requirements TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_jamaah_status ON jamaah(status);
CREATE INDEX idx_jamaah_health ON jamaah(health_status);
CREATE INDEX idx_jamaah_group ON jamaah(group_id);
CREATE INDEX idx_jamaah_email ON jamaah(email);

CREATE TABLE IF NOT EXISTS flight_bookings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  jamaah_id UUID NOT NULL REFERENCES jamaah(id) ON DELETE CASCADE,
  flight_number VARCHAR(50) NOT NULL,
  airline VARCHAR(100),
  departure_date DATE NOT NULL,
  departure_time TIME,
  arrival_date DATE,
  arrival_time TIME,
  departure_airport VARCHAR(10),
  arrival_airport VARCHAR(10),
  seat_number VARCHAR(20),
  booking_status VARCHAR(20) DEFAULT 'booked', -- booked, checked_in, cancelled
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_flight_jamaah ON flight_bookings(jamaah_id);
CREATE INDEX idx_flight_departure ON flight_bookings(departure_date);

CREATE TABLE IF NOT EXISTS accommodations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  jamaah_id UUID NOT NULL REFERENCES jamaah(id) ON DELETE CASCADE,
  accommodation_name VARCHAR(255) NOT NULL,
  location VARCHAR(255),
  check_in_date DATE,
  check_out_date DATE,
  room_number VARCHAR(50),
  room_type VARCHAR(50),
  status VARCHAR(20) DEFAULT 'booked', -- booked, checked_in, checked_out, cancelled
  contact_phone VARCHAR(20),
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_accommodation_jamaah ON accommodations(jamaah_id);
CREATE INDEX idx_accommodation_checkin ON accommodations(check_in_date);

CREATE TABLE IF NOT EXISTS health_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  jamaah_id UUID NOT NULL REFERENCES jamaah(id) ON DELETE CASCADE,
  check_date DATE NOT NULL,
  check_time TIME,
  blood_pressure VARCHAR(20),
  temperature DECIMAL(5, 2),
  heart_rate INTEGER,
  medical_conditions TEXT,
  medications TEXT,
  allergies TEXT,
  checked_by UUID REFERENCES users(id),
  status VARCHAR(20), -- cleared, restricted, not_cleared
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_health_jamaah ON health_records(jamaah_id);
CREATE INDEX idx_health_date ON health_records(check_date);

-- ============================================================================
-- Kewangan (Finance)
-- ============================================================================

CREATE TABLE IF NOT EXISTS budgets (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id),
  fiscal_year VARCHAR(9),
  total_allocation DECIMAL(15, 2) NOT NULL,
  status VARCHAR(20) DEFAULT 'approved', -- draft, submitted, approved, expired
  created_by UUID NOT NULL REFERENCES users(id),
  approved_by UUID REFERENCES users(id),
  approved_date TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_budgets_dept ON budgets(department_id);
CREATE INDEX idx_budgets_year ON budgets(fiscal_year);
CREATE INDEX idx_budgets_status ON budgets(status);

CREATE TABLE IF NOT EXISTS expenses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  budget_id UUID NOT NULL REFERENCES budgets(id),
  category VARCHAR(100) NOT NULL,
  description TEXT,
  amount DECIMAL(15, 2) NOT NULL,
  expense_date DATE NOT NULL,
  vendor VARCHAR(255),
  receipt_number VARCHAR(100),
  status VARCHAR(20) DEFAULT 'pending', -- pending, approved, rejected, paid
  submitted_by UUID NOT NULL REFERENCES users(id),
  approved_by UUID REFERENCES users(id),
  approved_date TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_expenses_budget ON expenses(budget_id);
CREATE INDEX idx_expenses_date ON expenses(expense_date);
CREATE INDEX idx_expenses_status ON expenses(status);

CREATE TABLE IF NOT EXISTS transactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  transaction_type VARCHAR(20) NOT NULL, -- income, expense, transfer
  from_account VARCHAR(100),
  to_account VARCHAR(100),
  amount DECIMAL(15, 2) NOT NULL,
  currency VARCHAR(3) DEFAULT 'MYR',
  reference_number VARCHAR(100),
  description TEXT,
  transaction_date DATE NOT NULL,
  recorded_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_transactions_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_type ON transactions(transaction_type);

CREATE TABLE IF NOT EXISTS financial_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  report_month DATE NOT NULL,
  total_income DECIMAL(15, 2),
  total_expenses DECIMAL(15, 2),
  net_balance DECIMAL(15, 2),
  generated_by UUID NOT NULL REFERENCES users(id),
  generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_financial_reports_month ON financial_reports(report_month);

-- ============================================================================
-- Pemasaran (Marketing)
-- ============================================================================

CREATE TABLE IF NOT EXISTS campaigns (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  campaign_type VARCHAR(50), -- email, social, event, promotion
  status VARCHAR(20) DEFAULT 'draft', -- draft, active, paused, completed, cancelled
  start_date DATE,
  end_date DATE,
  budget DECIMAL(15, 2),
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_campaigns_status ON campaigns(status);
CREATE INDEX idx_campaigns_start_date ON campaigns(start_date);

CREATE TABLE IF NOT EXISTS leads (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  campaign_id UUID REFERENCES campaigns(id),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(20),
  company VARCHAR(255),
  interest_level VARCHAR(20), -- high, medium, low
  status VARCHAR(20) DEFAULT 'new', -- new, contacted, qualified, converted, rejected
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_leads_campaign ON leads(campaign_id);
CREATE INDEX idx_leads_status ON leads(status);
CREATE INDEX idx_leads_email ON leads(email);

CREATE TABLE IF NOT EXISTS campaign_metrics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  campaign_id UUID NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
  metric_date DATE NOT NULL,
  impressions INTEGER DEFAULT 0,
  clicks INTEGER DEFAULT 0,
  conversions INTEGER DEFAULT 0,
  cost_per_click DECIMAL(10, 2),
  click_through_rate DECIMAL(5, 2),
  conversion_rate DECIMAL(5, 2),
  revenue DECIMAL(15, 2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_campaign_metrics_campaign ON campaign_metrics(campaign_id);
CREATE INDEX idx_campaign_metrics_date ON campaign_metrics(metric_date);

CREATE TABLE IF NOT EXISTS social_media (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  platform VARCHAR(50), -- facebook, instagram, twitter, tiktok
  follower_count INTEGER,
  engagement_rate DECIMAL(5, 2),
  posts_this_month INTEGER,
  reach_this_month INTEGER,
  impressions_this_month INTEGER,
  last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_social_platform ON social_media(platform);

-- ============================================================================
-- Operasi Harian (Daily Operations)
-- ============================================================================

CREATE TABLE IF NOT EXISTS daily_tasks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  status VARCHAR(20) DEFAULT 'pending', -- pending, in_progress, completed, overdue, cancelled
  priority VARCHAR(20) DEFAULT 'medium', -- low, medium, high, critical
  assigned_to UUID REFERENCES users(id),
  due_date DATE,
  due_time TIME,
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP
);

CREATE INDEX idx_daily_tasks_dept ON daily_tasks(department_id);
CREATE INDEX idx_daily_tasks_status ON daily_tasks(status);
CREATE INDEX idx_daily_tasks_assigned ON daily_tasks(assigned_to);
CREATE INDEX idx_daily_tasks_due_date ON daily_tasks(due_date);

CREATE TABLE IF NOT EXISTS team_availability (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  status VARCHAR(20), -- available, unavailable, on_leave, sick, remote
  hours_available DECIMAL(5, 2),
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id, date)
);

CREATE INDEX idx_team_availability_user ON team_availability(user_id);
CREATE INDEX idx_team_availability_date ON team_availability(date);

CREATE TABLE IF NOT EXISTS incidents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  severity VARCHAR(20), -- critical, high, medium, low
  status VARCHAR(20) DEFAULT 'open', -- open, in_progress, resolved, closed
  reported_by UUID NOT NULL REFERENCES users(id),
  assigned_to UUID REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  resolved_at TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_incidents_dept ON incidents(department_id);
CREATE INDEX idx_incidents_status ON incidents(status);
CREATE INDEX idx_incidents_severity ON incidents(severity);

CREATE TABLE IF NOT EXISTS daily_kpis (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  department_id UUID NOT NULL REFERENCES departments(id),
  metric_name VARCHAR(255) NOT NULL,
  metric_value DECIMAL(15, 2),
  target_value DECIMAL(15, 2),
  unit VARCHAR(50),
  measurement_date DATE NOT NULL,
  status VARCHAR(20), -- on_track, at_risk, below_target
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_daily_kpis_dept ON daily_kpis(department_id);
CREATE INDEX idx_daily_kpis_date ON daily_kpis(measurement_date);

-- ============================================================================
-- Notifications & Logging
-- ============================================================================

CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR(50), -- info, warning, error, success
  link VARCHAR(500),
  is_read BOOLEAN DEFAULT FALSE,
  read_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(is_read);

CREATE TABLE IF NOT EXISTS activity_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  action VARCHAR(100) NOT NULL,
  table_name VARCHAR(100),
  record_id VARCHAR(100),
  old_value TEXT,
  new_value TEXT,
  ip_address VARCHAR(45),
  user_agent TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_activity_logs_user ON activity_logs(user_id);
CREATE INDEX idx_activity_logs_table ON activity_logs(table_name);
CREATE INDEX idx_activity_logs_created ON activity_logs(created_at);

-- ============================================================================
-- Database Triggers for Automatic Timestamps
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_departments_updated_at BEFORE UPDATE ON departments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_jamaah_updated_at BEFORE UPDATE ON jamaah
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_admin_tasks_updated_at BEFORE UPDATE ON admin_tasks
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_daily_tasks_updated_at BEFORE UPDATE ON daily_tasks
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- Views for Dashboard
-- ============================================================================

CREATE OR REPLACE VIEW v_department_overview AS
SELECT
  d.id,
  d.name,
  d.code,
  COUNT(DISTINCT du.user_id) as staff_count,
  COUNT(DISTINCT dt.id) as active_tasks,
  COUNT(DISTINCT i.id) as open_incidents,
  d.status,
  d.updated_at
FROM departments d
LEFT JOIN department_users du ON d.id = du.department_id
LEFT JOIN daily_tasks dt ON d.id = dt.department_id AND dt.status IN ('pending', 'in_progress')
LEFT JOIN incidents i ON d.id = i.department_id AND i.status IN ('open', 'in_progress')
GROUP BY d.id, d.name, d.code, d.status, d.updated_at;

CREATE OR REPLACE VIEW v_jamaah_status_summary AS
SELECT
  COUNT(*) as total_jamaah,
  SUM(CASE WHEN status = 'registered' THEN 1 ELSE 0 END) as registered,
  SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved,
  SUM(CASE WHEN status = 'departed' THEN 1 ELSE 0 END) as departed,
  SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as completed,
  SUM(CASE WHEN health_status = 'cleared' THEN 1 ELSE 0 END) as health_cleared,
  SUM(CASE WHEN health_status = 'not_cleared' THEN 1 ELSE 0 END) as health_not_cleared
FROM jamaah;

CREATE OR REPLACE VIEW v_financial_summary AS
SELECT
  d.id,
  d.name,
  b.fiscal_year,
  b.total_allocation,
  COALESCE(SUM(e.amount), 0) as total_spent,
  (b.total_allocation - COALESCE(SUM(e.amount), 0)) as remaining_balance
FROM departments d
LEFT JOIN budgets b ON d.id = b.department_id
LEFT JOIN expenses e ON b.id = e.budget_id AND e.status IN ('approved', 'paid')
GROUP BY d.id, d.name, b.fiscal_year, b.total_allocation;

CREATE OR REPLACE VIEW v_marketing_performance AS
SELECT
  c.id,
  c.name,
  c.campaign_type,
  c.status,
  COUNT(DISTINCT l.id) as total_leads,
  SUM(CASE WHEN l.status = 'converted' THEN 1 ELSE 0 END) as conversions,
  SUM(cm.impressions) as total_impressions,
  SUM(cm.clicks) as total_clicks,
  SUM(cm.revenue) as total_revenue
FROM campaigns c
LEFT JOIN leads l ON c.id = l.campaign_id
LEFT JOIN campaign_metrics cm ON c.id = cm.campaign_id
GROUP BY c.id, c.name, c.campaign_type, c.status;

-- ============================================================================
-- Performance Indexes
-- ============================================================================

CREATE INDEX idx_activity_logs_timestamp ON activity_logs(created_at DESC);
CREATE INDEX idx_users_created_at ON users(created_at DESC);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);
