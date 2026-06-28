-- Create database if not exists
CREATE DATABASE attendance_db;

-- Use the database
\c attendance_db;

-- Create employees table
CREATE TABLE employees (
  id SERIAL PRIMARY KEY,
  nip VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100),
  password_hash VARCHAR(255) NOT NULL,
  face_hash TEXT,
  profile_picture_url VARCHAR(255),
  is_admin BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create index for faster NIP lookup
CREATE INDEX idx_employees_nip ON employees(nip);

-- Create attendance_records table
CREATE TABLE attendance_records (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER REFERENCES employees(id),
  timestamp TIMESTAMP NOT NULL,
  status VARCHAR(20) NOT NULL, -- 'check_in' or 'check_out'
  photo_hash VARCHAR(255),
  gps_lat DECIMAL(10, 8),
  gps_lng DECIMAL(11, 8),
  verification_status JSONB, -- { face_match: bool, uniform_match: bool, gps_valid: bool }
  synced_to_server BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create uniform_schedules table
CREATE TABLE uniform_schedules (
  id SERIAL PRIMARY KEY,
  day_of_week INTEGER NOT NULL, -- 0=Sunday, 1=Monday, ..., 6=Saturday
  uniform_type VARCHAR(50) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create holidays table
CREATE TABLE holidays (
  id SERIAL PRIMARY KEY,
  date DATE UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL,
  is_recurring BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create wfh_policies table
CREATE TABLE wfh_policies (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER REFERENCES employees(id),
  date DATE NOT NULL,
  is_wfh BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(employee_id, date)
);

-- Insert default uniform schedules
INSERT INTO uniform_schedules (day_of_week, uniform_type) VALUES
  (1, 'kakhy'), -- Monday
  (2, 'kakhy'), -- Tuesday
  (3, 'putih-hitam'), -- Wednesday
  (4, 'batik'), -- Thursday
  (5, 'olahraga'); -- Friday