DROP DATABASE IF EXISTS hotel_db;
CREATE DATABASE hotel_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hotel_db;

DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS hotels;
DROP TABLE IF EXISTS users;

-- Users Table
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fullName VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) UNIQUE,
    password VARCHAR(255),
    role ENUM('admin', 'user') DEFAULT 'user'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Hotels Table
CREATE TABLE hotels (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    location VARCHAR(255) NOT NULL DEFAULT 'Davanagere, Karnataka',
    description TEXT,
    image VARCHAR(500),
    basePrice DECIMAL(10, 2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Reservations Table
CREATE TABLE reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    userId INT NOT NULL,
    hotelId INT NOT NULL,
    roomType VARCHAR(50) NOT NULL,
    numRooms INT NOT NULL,
    guests INT NOT NULL,
    checkIn DATE NOT NULL,
    checkOut DATE NOT NULL,
    totalPrice DECIMAL(10, 2) NOT NULL,
    status ENUM('Confirmed', 'Cancelled') DEFAULT 'Confirmed',
    FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (hotelId) REFERENCES hotels(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert Default Admin
INSERT INTO users (fullName, email, phone, password, role) VALUES ('Admin', 'admin@luxe.com', 'Admin', 'c21e11fab69d0baed46f830dc35e6a31:fc7299680f493c22165721a13819d84868806d83345927e8800b7b6ce1b19280', 'admin');

-- Insert Davanagere Hotels
INSERT INTO hotels (name, location, description, image, basePrice) VALUES 
('Hotel Pooja International', 'Davanagere, Karnataka', 'Business hotel with conference halls and spacious rooms.', 'https://images.unsplash.com/photo-1564501049412-61c2a3083791?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', 1200.00),
('Hotel Sai International', 'Davanagere, Karnataka', 'Elegant hotel with central location and modern amenities.', 'https://images.unsplash.com/photo-1582719508461-905c673771fd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', 1500.00),
('Srigandha Residency', 'Davanagere, Karnataka', 'Budget-friendly and modern stay for travelers.', 'https://images.unsplash.com/photo-1549294413-26f195200c16?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', 1100.00),
('Ashok Inn Hotel', 'Davanagere, Karnataka', 'Premium hotel with business facilities and dining.', 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', 2000.00),
('Hotel Shoven', 'Davanagere, Karnataka', 'Compact and affordable hotel near local transit.', 'https://images.unsplash.com/photo-1505691938895-1758d7feb511?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', 1050.00),
('Hotel Veeresh International', 'Davanagere, Karnataka', 'Family-friendly hotel with spacious rooms and dining area.', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', 1350.00);
