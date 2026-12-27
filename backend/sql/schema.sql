-- GPS Track MySQL 8+ Database Schema
CREATE DATABASE IF NOT EXISTS gps_track
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE gps_track;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(60) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  role ENUM('admin', 'operator', 'client') NOT NULL DEFAULT 'client',
  phone VARCHAR(30) NOT NULL UNIQUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS vehicles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  owner_id INT NOT NULL,
  plate_number VARCHAR(30) NOT NULL UNIQUE,
  model_name VARCHAR(80) NOT NULL,
  vehicle_type ENUM('bus', 'lorry', 'car', 'van', 'bike') NOT NULL DEFAULT 'car',
  imei VARCHAR(32) NOT NULL UNIQUE,
  protocol ENUM('gt06', 'teltonika', 'coban', 'json') NOT NULL DEFAULT 'gt06',
  speed_limit_kmh DECIMAL(5,2) NOT NULL DEFAULT 80.00,
  mileage_kmpl DECIMAL(5,2) NOT NULL DEFAULT 10.00,
  driver_name VARCHAR(80),
  driver_phone VARCHAR(30),
  engine_locked TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS latest_positions (
  vehicle_id INT PRIMARY KEY,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  heading DECIMAL(5,2) NOT NULL DEFAULT 0,
  speed_kmh DECIMAL(6,2) NOT NULL DEFAULT 0,
  today_km DECIMAL(9,2) NOT NULL DEFAULT 0,
  fuel_used_liters DECIMAL(9,3) NOT NULL DEFAULT 0,
  battery_percent TINYINT UNSIGNED NOT NULL DEFAULT 100,
  gsm_signal TINYINT UNSIGNED NOT NULL DEFAULT 4,
  satellites TINYINT UNSIGNED NOT NULL DEFAULT 0,
  ignition_on TINYINT(1) NOT NULL DEFAULT 0,
  ac_on TINYINT(1) NOT NULL DEFAULT 0,
  status ENUM('running', 'overspeed', 'idle', 'stopped') NOT NULL DEFAULT 'stopped',
  address VARCHAR(255),
  status_since DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS gps_positions (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id INT NOT NULL,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  heading DECIMAL(5,2) NOT NULL DEFAULT 0,
  speed_kmh DECIMAL(6,2) NOT NULL DEFAULT 0,
  ignition TINYINT(1) NOT NULL DEFAULT 0,
  satellites TINYINT UNSIGNED NOT NULL DEFAULT 0,
  recorded_at DATETIME NOT NULL,
  raw_payload JSON NULL,
  INDEX idx_vehicle_time (vehicle_id, recorded_at),
  FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS geofences (
  id INT AUTO_INCREMENT PRIMARY KEY,
  owner_id INT NOT NULL,
  name VARCHAR(120) NOT NULL,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  radius_meters INT NOT NULL DEFAULT 1500,
  notify_enter TINYINT(1) NOT NULL DEFAULT 1,
  notify_exit TINYINT(1) NOT NULL DEFAULT 1,
  active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS alerts (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id INT NOT NULL,
  alert_type ENUM('overspeed', 'idle', 'geofence_enter', 'geofence_exit', 'low_battery', 'engine_lock', 'engine_unlock') NOT NULL,
  message VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  acknowledged TINYINT(1) NOT NULL DEFAULT 0,
  FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS fuel_prices (
  id INT PRIMARY KEY,
  diesel_price DECIMAL(6,2) NOT NULL DEFAULT 92.40,
  petrol_price DECIMAL(6,2) NOT NULL DEFAULT 100.75,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS support_tickets (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  vehicle_plate VARCHAR(30),
  subject VARCHAR(150) NOT NULL,
  message TEXT NOT NULL,
  reply TEXT,
  status ENUM('open', 'answered', 'closed') NOT NULL DEFAULT 'open',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS device_commands (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id INT NOT NULL,
  command ENUM('lock', 'unlock', 'reboot', 'status') NOT NULL,
  status ENUM('queued', 'sent', 'acked', 'failed') NOT NULL DEFAULT 'queued',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
);

-- Seed default fuel prices
INSERT IGNORE INTO fuel_prices (id, diesel_price, petrol_price) VALUES (1, 92.40, 100.75);

-- Seed demo admin user (password: admin123 — change in production!)
-- Hash generated for "admin123" using bcryptjs cost 10
INSERT IGNORE INTO users (id, username, password_hash, full_name, role, phone)
VALUES (1, 'admin', '$2a$10$JF5gYdtsI5ZJgIHv7VfcruPxbHjhONdAI5bkkPkvsY95J7u1Z1cxK', 'Fleet Admin', 'admin', '+919000000000');

-- Seed sample Bus, Lorry, Car, Van, Bike
INSERT IGNORE INTO vehicles (id, owner_id, plate_number, model_name, vehicle_type, imei, protocol, speed_limit_kmh, mileage_kmpl, driver_name, driver_phone) VALUES
  (1, 1, 'TN01AB-4410', 'Volvo B9R AC', 'bus', '864201050011221', 'gt06', 80, 4.5, 'Karthik M', '+91 98401 11220'),
  (2, 1, 'TN09CL-7821', 'Ashok Leyland 16T', 'lorry', '864201050011222', 'teltonika', 75, 5.5, 'Suresh R', '+91 98402 44551'),
  (3, 1, 'TN10DX-2953', 'Swift Dzire', 'car', '864201050011223', 'gt06', 90, 16.0, 'Prakash V', '+91 98403 33119'),
  (4, 1, 'TN22BV-7366', 'Force Traveller', 'van', '864201050011224', 'coban', 80, 12.0, 'Manikandan S', '+91 98404 77882'),
  (5, 1, 'TN04QB-3328', 'Honda Activa 6G', 'bike', '864201050011228', 'gt06', 60, 48.0, 'Vignesh N', '+91 98408 22014');

INSERT IGNORE INTO latest_positions (vehicle_id, latitude, longitude, heading, speed_kmh, today_km, fuel_used_liters, battery_percent, gsm_signal, satellites, ignition_on, ac_on, status, address) VALUES
  (1, 13.0620000, 80.2190000, 62, 58, 142.6, 31.690, 92, 4, 13, 1, 1, 'running', 'Koyambedu Bus Terminus, Chennai'),
  (2, 12.9780000, 79.9610000, 255, 88, 218.4, 39.710, 78, 3, 12, 1, 0, 'overspeed', 'NH-48 Sriperumbudur Toll Plaza'),
  (3, 13.0580000, 80.2640000, 0, 0, 0.0, 0.000, 86, 4, 10, 0, 0, 'stopped', 'Mount Road, Anna Salai, Chennai'),
  (4, 12.9249000, 80.1000000, 180, 0, 46.2, 3.850, 64, 3, 14, 1, 1, 'idle', 'GST Road, Tambaram, Chennai'),
  (5, 13.0680000, 80.1710000, 120, 0, 23.1, 0.480, 44, 3, 10, 1, 0, 'idle', 'Bypass Road, Maduravoyal, Chennai');

-- Seed initial geofences, alerts, support tickets, and sample GPS history
INSERT IGNORE INTO geofences (id, owner_id, name, latitude, longitude, radius_meters, notify_enter, notify_exit, active) VALUES
  (1, 1, 'Chennai Central Depot', 13.0620000, 80.2190000, 1500, 1, 1, 1),
  (2, 1, 'Oragadam Industrial Hub', 12.8380000, 79.9690000, 2500, 1, 1, 1),
  (3, 1, 'Sriperumbudur Highway Check', 12.9780000, 79.9610000, 1800, 1, 1, 1);

INSERT IGNORE INTO alerts (id, vehicle_id, alert_type, message) VALUES
  (1, 2, 'overspeed', 'Exceeded 75 km/h limit (recorded 88 km/h near NH-48 Toll).'),
  (2, 4, 'idle', 'Engine running while stationary for 24 minutes.'),
  (3, 5, 'low_battery', 'GPS tracker internal battery dropped below 45%.');

INSERT IGNORE INTO support_tickets (id, user_id, vehicle_plate, subject, message, reply, status) VALUES
  (1, 1, 'TN01AB-4410', 'GPS antenna check', 'Confirm GT06 antenna placement on bus roof.', 'Verified signal strength at 13 satellites.', 'answered'),
  (2, 1, 'TN09CL-7821', 'Fuel sensor calibration', 'Need calibration chart added for 250L diesel tank.', NULL, 'open');

INSERT IGNORE INTO gps_positions (id, vehicle_id, latitude, longitude, heading, speed_kmh, ignition, satellites, recorded_at) VALUES
  (1, 1, 13.0400000, 80.1950000, 58, 42, 1, 12, DATE_SUB(NOW(), INTERVAL 35 MINUTE)),
  (2, 1, 13.0445000, 80.2002000, 60, 48, 1, 13, DATE_SUB(NOW(), INTERVAL 30 MINUTE)),
  (3, 1, 13.0492000, 80.2054000, 62, 54, 1, 13, DATE_SUB(NOW(), INTERVAL 25 MINUTE)),
  (4, 1, 13.0540000, 80.2108000, 61, 56, 1, 13, DATE_SUB(NOW(), INTERVAL 20 MINUTE)),
  (5, 1, 13.0581000, 80.2149000, 62, 52, 1, 13, DATE_SUB(NOW(), INTERVAL 15 MINUTE)),
  (6, 1, 13.0620000, 80.2190000, 62, 58, 1, 13, DATE_SUB(NOW(), INTERVAL 10 MINUTE)),
  (7, 2, 12.9900000, 79.9950000, 250, 72, 1, 11, DATE_SUB(NOW(), INTERVAL 30 MINUTE)),
  (8, 2, 12.9860000, 79.9830000, 252, 79, 1, 12, DATE_SUB(NOW(), INTERVAL 20 MINUTE)),
  (9, 2, 12.9820000, 79.9720000, 254, 84, 1, 12, DATE_SUB(NOW(), INTERVAL 10 MINUTE)),
  (10, 2, 12.9780000, 79.9610000, 255, 88, 1, 12, DATE_SUB(NOW(), INTERVAL 2 MINUTE));
