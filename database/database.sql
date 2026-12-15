-- CampusSportsBooking V1.0 | MySQL 8.0.16+ / InnoDB
-- Fresh installation. Existing tables/data are not dropped; do not rerun over existing schema.
CREATE DATABASE IF NOT EXISTS campus_sports CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_sports;
SET time_zone = '+08:00';

CREATE TABLE users (
 user_id INT AUTO_INCREMENT PRIMARY KEY,
 full_name VARCHAR(100) NOT NULL,
 student_staff_id VARCHAR(30) NOT NULL UNIQUE,
 email VARCHAR(100) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 phone VARCHAR(20) NOT NULL,
 role ENUM('USER','ADMIN') NOT NULL DEFAULT 'USER',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE categories (
 category_id INT AUTO_INCREMENT PRIMARY KEY,
 category_name VARCHAR(100) NOT NULL UNIQUE,
 description TEXT
) ENGINE=InnoDB;

CREATE TABLE facilities (
 facility_id INT AUTO_INCREMENT PRIMARY KEY,
 category_id INT NOT NULL,
 facility_name VARCHAR(100) NOT NULL,
 location VARCHAR(200) NOT NULL,
 capacity INT NOT NULL CHECK (capacity > 0),
 description TEXT NOT NULL,
 rules TEXT NOT NULL,
 opening_time TIME NOT NULL,
 closing_time TIME NOT NULL,
 hourly_rate DECIMAL(10,2) NOT NULL CHECK (hourly_rate >= 0),
 image_url VARCHAR(255),
 status ENUM('ACTIVE','MAINTENANCE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_facility_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
 CONSTRAINT ck_facility_hours CHECK (opening_time >= '00:00:00' AND closing_time <= '23:59:59' AND closing_time > opening_time AND MINUTE(opening_time)=0 AND SECOND(opening_time)=0 AND MINUTE(closing_time)=0 AND SECOND(closing_time)=0)
) ENGINE=InnoDB;

-- Create bookings before time_slots so the active reservation FK can be declared directly.
CREATE TABLE bookings (
 booking_id INT AUTO_INCREMENT PRIMARY KEY,
 booking_reference VARCHAR(50) NOT NULL UNIQUE,
 user_id INT NOT NULL,
 facility_id INT NOT NULL,
 booking_date DATE NOT NULL,
 facility_fee DECIMAL(10,2) NOT NULL CHECK (facility_fee >= 0),
 equipment_fee DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (equipment_fee >= 0),
 total_fee DECIMAL(10,2) NOT NULL CHECK (total_fee >= 0),
 status ENUM('CONFIRMED','CANCELLED','COMPLETED') NOT NULL DEFAULT 'CONFIRMED',
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 cancelled_at DATETIME NULL,
 UNIQUE KEY uq_booking_scope (booking_id,facility_id,booking_date),
 KEY ix_booking_user_date (user_id,booking_date),
 FOREIGN KEY (user_id) REFERENCES users(user_id),
 FOREIGN KEY (facility_id) REFERENCES facilities(facility_id),
 CHECK (total_fee = facility_fee + equipment_fee),
 CHECK ((status='CANCELLED' AND cancelled_at IS NOT NULL) OR (status<>'CANCELLED' AND cancelled_at IS NULL))
) ENGINE=InnoDB;

CREATE TABLE time_slots (
 slot_id INT AUTO_INCREMENT PRIMARY KEY,
 facility_id INT NOT NULL,
 slot_date DATE NOT NULL,
 start_time TIME NOT NULL,
 end_time TIME NOT NULL,
 status ENUM('OPEN','BLOCKED') NOT NULL DEFAULT 'OPEN',
 reserved_booking_id INT NULL,
 UNIQUE KEY uq_facility_date_start (facility_id,slot_date,start_time),
 FOREIGN KEY (facility_id) REFERENCES facilities(facility_id),
 CONSTRAINT fk_slot_active_booking FOREIGN KEY (reserved_booking_id,facility_id,slot_date) REFERENCES bookings(booking_id,facility_id,booking_date),
 CHECK (start_time >= '00:00:00' AND end_time <= '23:59:59' AND TIME_TO_SEC(end_time)-TIME_TO_SEC(start_time)=3600 AND MINUTE(start_time)=0 AND SECOND(start_time)=0),
 CHECK (status='OPEN' OR reserved_booking_id IS NULL)
) ENGINE=InnoDB;

CREATE TABLE booking_slots (
 booking_slot_id INT AUTO_INCREMENT PRIMARY KEY,
 booking_id INT NOT NULL,
 slot_id INT NOT NULL,
 slot_price DECIMAL(10,2) NOT NULL CHECK (slot_price >= 0),
 UNIQUE KEY uq_booking_slot (booking_id,slot_id),
 FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
 FOREIGN KEY (slot_id) REFERENCES time_slots(slot_id)
) ENGINE=InnoDB;

CREATE TABLE equipment (
 equipment_id INT AUTO_INCREMENT PRIMARY KEY,
 facility_id INT NOT NULL,
 equipment_name VARCHAR(100) NOT NULL,
 rental_price DECIMAL(10,2) NOT NULL CHECK (rental_price >= 0),
 description TEXT,
 status ENUM('AVAILABLE','UNAVAILABLE') NOT NULL DEFAULT 'AVAILABLE',
 UNIQUE KEY uq_facility_equipment (facility_id,equipment_name),
 FOREIGN KEY (facility_id) REFERENCES facilities(facility_id)
) ENGINE=InnoDB;

CREATE TABLE booking_equipment (
 booking_equipment_id INT AUTO_INCREMENT PRIMARY KEY,
 booking_id INT NOT NULL,
 equipment_id INT NOT NULL,
 quantity INT NOT NULL CHECK (quantity > 0),
 unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
 UNIQUE KEY uq_booking_equipment (booking_id,equipment_id),
 FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
 FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id)
) ENGINE=InnoDB;

CREATE TABLE reviews (
 review_id INT AUTO_INCREMENT PRIMARY KEY,
 user_id INT NOT NULL,
 facility_id INT NOT NULL,
 rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
 comment TEXT,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (user_id) REFERENCES users(user_id),
 FOREIGN KEY (facility_id) REFERENCES facilities(facility_id)
) ENGINE=InnoDB;

-- Read-only availability for browsing. Recheck under lock when booking.
CREATE SQL SECURITY INVOKER VIEW available_facility_slots AS
SELECT s.slot_id, s.facility_id, f.facility_name, s.slot_date, s.start_time, s.end_time, f.hourly_rate
FROM time_slots s JOIN facilities f ON f.facility_id = s.facility_id
WHERE f.status = 'ACTIVE' AND s.status = 'OPEN' AND s.reserved_booking_id IS NULL
  AND s.start_time >= f.opening_time AND s.end_time <= f.closing_time
  AND TIMESTAMP(s.slot_date, s.start_time) > UTC_TIMESTAMP() + INTERVAL 8 HOUR;

-- Fictional demonstration data for a fresh database.
USE campus_sports;
SET time_zone = '+08:00';
START TRANSACTION;
INSERT INTO users (user_id,full_name,student_staff_id,email,password_hash,phone,role) VALUES
(1,'Demo Administrator','DEMO-ADMIN','admin@example.test','pbkdf2-sha256$600000$m1KMvWxp0o++CNFOVnTOOw==$UtvW9pc6/nZvbuDmrN7dg8347GYV0Y4UdkKfS73vf1Q=','0100000001','ADMIN'),
(2,'Demo Student','DEMO-USER','user@example.test','pbkdf2-sha256$600000$aXsFXH5GpiIVwwVG1AebHg==$wjybRn3KY9owYGLkqOBKLO6cClTs9rff2r5e7v9ZuJk=','0100000002','USER');
INSERT INTO categories (category_id,category_name,description) VALUES
(1,'Racket Sports','Racket and court sports'),(2,'Team Sports','Team ball sports'),(3,'Fitness','Fitness facilities'),(4,'Aquatic','Water sports');
INSERT INTO facilities (facility_id,category_id,facility_name,location,capacity,description,rules,opening_time,closing_time,hourly_rate,image_url,status) VALUES
(1,1,'Badminton Court A','Demo Sports Hall',4,'Indoor court A.','Wear indoor sports shoes.','08:00:00','22:00:00',10,NULL,'ACTIVE'),
(2,1,'Badminton Court B','Demo Sports Hall',4,'Indoor court B.','Wear indoor sports shoes.','08:00:00','22:00:00',10,NULL,'ACTIVE'),
(3,2,'Basketball Court','Demo Outdoor Courts',10,'Outdoor basketball court.','Use appropriate shoes.','08:00:00','20:00:00',20,NULL,'ACTIVE'),
(4,1,'Tennis Court','Demo Outdoor Courts',4,'Outdoor tennis court.','Bring suitable equipment.','08:00:00','20:00:00',15,NULL,'ACTIVE'),
(5,2,'Futsal Court','Demo Sports Field',10,'Five-a-side pitch.','No metal studs.','08:00:00','22:00:00',30,NULL,'ACTIVE'),
(6,4,'Swimming Pool','Demo Aquatic Centre',20,'Shared pool booked as one facility in V1.0.','Follow pool safety rules.','09:00:00','18:00:00',12,NULL,'MAINTENANCE'),
(7,3,'Gym','Demo Fitness Centre',15,'Fitness room.','Use equipment safely.','08:00:00','21:00:00',8,NULL,'ACTIVE');
INSERT INTO equipment (equipment_id,facility_id,equipment_name,rental_price,description) VALUES
(1,1,'Badminton Racket',5,'Per item per order'),(2,1,'Shuttlecock',3,'Per item per order'),(3,2,'Badminton Racket',5,'Per item per order'),(4,3,'Basketball',5,'Per item per order'),(5,4,'Tennis Racket',8,'Per item per order'),(6,5,'Football',5,'Per item per order');
INSERT INTO reviews (user_id,facility_id,rating,comment) VALUES (2,1,5,'Demo review: clean court.'),(2,3,4,'Demo review: good space.');
-- Seed seven future days of hourly slots. Use Generate 7 Days in Time Slots to extend the schedule.
INSERT INTO time_slots(facility_id,slot_date,start_time,end_time)
WITH RECURSIVE days(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM days WHERE n<7),
hours(n) AS (SELECT 0 UNION ALL SELECT n+1 FROM hours WHERE n<22)
SELECT f.facility_id, DATE_ADD(CURDATE(),INTERVAL d.n DAY), MAKETIME(h.n,0,0), MAKETIME(h.n+1,0,0)
FROM facilities f CROSS JOIN days d CROSS JOIN hours h
WHERE MAKETIME(h.n,0,0)>=f.opening_time AND MAKETIME(h.n+1,0,0)<=f.closing_time;
INSERT INTO bookings (booking_id,booking_reference,user_id,facility_id,booking_date,facility_fee,equipment_fee,total_fee,status)
VALUES(1,'BK-DEMO-0001',2,1,DATE_ADD(CURDATE(),INTERVAL 1 DAY),10,5,15,'CONFIRMED');
INSERT INTO booking_slots(booking_id,slot_id,slot_price)
SELECT 1,slot_id,10 FROM time_slots WHERE facility_id=1 AND slot_date=DATE_ADD(CURDATE(),INTERVAL 1 DAY) AND start_time='09:00:00';
UPDATE time_slots SET reserved_booking_id=1 WHERE facility_id=1 AND slot_date=DATE_ADD(CURDATE(),INTERVAL 1 DAY) AND start_time='09:00:00';
INSERT INTO booking_equipment(booking_id,equipment_id,quantity,unit_price) VALUES (1,1,1,5);
COMMIT;
