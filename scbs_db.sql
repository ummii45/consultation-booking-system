CREATE DATABASE IF NOT EXISTS scbs_db;
USE scbs_db;

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS consultationSlot;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS lecturer;

CREATE TABLE student (
student_id VARCHAR(20) PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) UNIQUE NOT NULL,
password VARCHAR(255) NOT NULL
);

CREATE TABLE lecturer (
lecturer_id VARCHAR(20) PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) UNIQUE NOT NULL,
password VARCHAR(255) NOT NULL,
department VARCHAR(100)
);

CREATE TABLE consultationSlot (
slot_id INT AUTO_INCREMENT PRIMARY KEY,
lecturer_id VARCHAR(20) NOT NULL,
slot_date DATE NOT NULL,
start_time TIME NOT NULL,
end_time TIME NOT NULL,
mode VARCHAR(50) NOT NULL,
location_or_link VARCHAR(255),
status VARCHAR(20) DEFAULT 'Available',
FOREIGN KEY (lecturer_id) REFERENCES lecturer(lecturer_id) ON DELETE CASCADE
);

CREATE TABLE bookings (
booking_id INT AUTO_INCREMENT PRIMARY KEY,
slot_id INT NOT NULL,
student_id VARCHAR(20) NOT NULL,
topic VARCHAR(255) NOT NULL,
booking_status VARCHAR(20) DEFAULT 'Pending',
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (slot_id) REFERENCES consultationSlot(slot_id) ON DELETE CASCADE,
FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE
);

-- Data contoh Pensyarah
INSERT INTO lecturer (lecturer_id, name, email, password, department) VALUES
('L001', 'Dr. Siti Aminah', 'siti@lecturer.edu.my', '1234', 'School of Computing'),
('L002', 'Dr. Ahmad Bin Hassan', 'ahmad@lecturer.edu.my', '1234', 'School of Computing'),
('L003', 'Dr. Sarah Elyana', 'sarah@lecturer.edu.my', '1234', 'School of Computing');

-- Data contoh Pelajar
INSERT INTO student (student_id, name, email, password) VALUES
('S001', 'Ahmad Ali', 'ali@student.edu.my', '1234'),
('314041', 'Nurul Natasya', 'natasya@student.edu.my', '1234'),
('313681', 'Mastura', 'mastura@student.edu.my', '1234'),
('314038', 'Ummi Nurshamila', 'ummi@student.edu.my', '1234');
