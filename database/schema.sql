-- EGP: Efficient Gateway for Paperless Attendance
-- Database schema for MySQL 8 / MariaDB 10.4+ (originally run on XAMPP)
--
-- This is a cleaned version of the original dump. All rows below are FAKE demo
-- data. No real student, parent, or school records are included.

CREATE DATABASE IF NOT EXISTS egp_rfid
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE egp_rfid;

-- Admin login for the desktop app
CREATE TABLE IF NOT EXISTS accounts (
  id       INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  password VARCHAR(50) NOT NULL   -- stored in plaintext in the original; see README
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Announcement text shown on the scan screen
CREATE TABLE IF NOT EXISTS announcement (
  id  INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  ann LONGTEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Registered students. id1 = tap-in card UID, id2 = tap-out card UID
CREATE TABLE IF NOT EXISTS person (
  id1      VARCHAR(50) NOT NULL UNIQUE,
  id2      VARCHAR(50) NOT NULL UNIQUE,
  Name     VARCHAR(50),
  LRN      VARCHAR(50),           -- Learner Reference Number
  Section  VARCHAR(50),
  Birthday VARCHAR(50),
  Contact  VARCHAR(50),           -- parent/guardian mobile number for SMS
  Picture  LONGBLOB
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- One row per student per day; Time_in / Time_out filled by the two readers
CREATE TABLE IF NOT EXISTS log (
  id1      VARCHAR(50),
  id2      VARCHAR(50),
  Name     VARCHAR(50),
  Section  VARCHAR(50),
  Month    VARCHAR(50),
  Date     VARCHAR(50),
  Time_in  VARCHAR(50),
  Time_out VARCHAR(50)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Branding shown on the kiosk (row id=1 is read by the app)
CREATE TABLE IF NOT EXISTS settings (
  id           INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  Heading      VARCHAR(255),
  Subheading   VARCHAR(255),
  Logo         LONGBLOB,
  Announcement LONGTEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- The Crystal Report reads from "log1". Expose the log table under that name.
CREATE OR REPLACE VIEW log1 AS SELECT * FROM log;

-- ---------------------------------------------------------------------------
-- Demo data (fake)
-- ---------------------------------------------------------------------------

-- Change this password before any real use.
INSERT INTO accounts (username, password) VALUES ('admin', 'change-me');

INSERT INTO settings (id, Heading, Subheading, Logo, Announcement) VALUES
  (1, 'Sample National High School', 'Senior High School Department', NULL,
   'Welcome back! Tap your card when you arrive and when you leave.');

INSERT INTO person (id1, id2, Name, LRN, Section, Birthday, Contact, Picture) VALUES
  ('0001000001', 'A1B2C3D4', 'Juan Dela Cruz',   '100000000001', 'ICT-12A', '2005-03-14', '09170000001', NULL),
  ('0001000002', 'A1B2C3D5', 'Maria Santos',     '100000000002', 'ICT-12A', '2005-07-02', '09170000002', NULL),
  ('0001000003', 'A1B2C3D6', 'Jose Reyes',       '100000000003', 'ICT-12B', '2005-11-23', '09170000003', NULL),
  ('0001000004', 'A1B2C3D7', 'Ana Garcia',       '100000000004', 'STEM-12A', '2006-01-09', '09170000004', NULL),
  ('0001000005', 'A1B2C3D8', 'Mark Villanueva',  '100000000005', 'STEM-12A', '2005-09-30', '09170000005', NULL);

INSERT INTO log (id1, id2, Name, Section, Month, Date, Time_in, Time_out) VALUES
  ('0001000001', 'A1B2C3D4', 'Juan Dela Cruz',  'ICT-12A',  'March', '03/04/2023', '7:02 AM', '4:31 PM'),
  ('0001000002', 'A1B2C3D5', 'Maria Santos',    'ICT-12A',  'March', '03/04/2023', '6:55 AM', '4:30 PM'),
  ('0001000003', 'A1B2C3D6', 'Jose Reyes',      'ICT-12B',  'March', '03/04/2023', '7:15 AM', NULL),
  ('0001000004', 'A1B2C3D7', 'Ana Garcia',      'STEM-12A', 'March', '03/04/2023', '6:48 AM', '4:35 PM');
