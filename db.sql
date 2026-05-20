CREATE DATABASE IF NOT EXISTS attendance_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE attendance_db;

CREATE TABLE IF NOT EXISTS employees (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('employee', 'admin') DEFAULT 'employee',
    department VARCHAR(80),
    designation VARCHAR(80),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS admin_users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS attendance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    punch_in_time DATETIME NULL,
    punch_out_time DATETIME NULL,
    working_hours DECIMAL(5,2) DEFAULT 0.00,
    location VARCHAR(255),
    selfie_url VARCHAR(500),
    status ENUM('present', 'absent', 'late', 'half_day') DEFAULT 'present',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE
);

ALTER TABLE employees ADD COLUMN department VARCHAR(80);
ALTER TABLE employees ADD COLUMN designation VARCHAR(80);
ALTER TABLE employees ADD COLUMN is_active BOOLEAN DEFAULT TRUE;
ALTER TABLE admin_users ADD COLUMN email VARCHAR(100) UNIQUE;
ALTER TABLE attendance ADD COLUMN selfie_url VARCHAR(500);
ALTER TABLE attendance ADD COLUMN updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

CREATE INDEX idx_attendance_employee_date ON attendance(employee_id, punch_in_time);
CREATE INDEX idx_attendance_status ON attendance(status);

INSERT INTO employees (first_name, last_name, email, password, role, department, designation)
VALUES
('Aarav', 'Sharma', 'aarav@company.com', '$2b$10$Qg1d266TIZIFI9PcMuGThepQ04bjkMIZ57CBImQjW0.4OF3ZFF7Km', 'employee', 'Engineering', 'Mobile Developer'),
('Priya', 'Mehta', 'priya@company.com', '$2b$10$Qg1d266TIZIFI9PcMuGThepQ04bjkMIZ57CBImQjW0.4OF3ZFF7Km', 'employee', 'Operations', 'Coordinator')
ON DUPLICATE KEY UPDATE email = VALUES(email);

INSERT INTO admin_users (username, email, password)
VALUES ('admin', 'admin@company.com', '$2b$10$d2.GQOiuJlhpNQ665LXWH.A6Haz0MZDXeJd4JnWtnSoDWLn6VIe3.')
ON DUPLICATE KEY UPDATE username = VALUES(username);
