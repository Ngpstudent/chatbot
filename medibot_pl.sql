-- Database Schema for MEDIBOT
CREATE DATABASE IF NOT EXISTS medibot_db;
USE medibot_db;

-- Table to store user information (Optional, for login)
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table to store symptoms and related conditions
CREATE TABLE IF NOT EXISTS symptoms (
    symptom_id INT AUTO_INCREMENT PRIMARY KEY,
    keyword VARCHAR(100) NOT NULL UNIQUE, -- e.g., 'fever', 'headache'
    associated_condition VARCHAR(100),    -- e.g., 'Viral Infection'
    severity_level ENUM('Normal', 'Urgent', 'Emergency') DEFAULT 'Normal',
    first_aid_instructions TEXT,
    follow_up_questions TEXT              -- JSON or separate string
);

-- Table to store chat history
CREATE TABLE IF NOT EXISTS chat_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT, -- Nullable for guest users
    user_message TEXT,
    bot_response TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- Admin Logs (for system updates)
CREATE TABLE IF NOT EXISTS admin_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    admin_action VARCHAR(255),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert Sample Data
INSERT INTO symptoms (keyword, associated_condition, severity_level, first_aid_instructions, follow_up_questions) VALUES 
('fever', 'Possible Infection', 'Normal', 'Drink plenty of fluids. Rest. Take Paracetamol if temp > 100°F.', 'How high is your temperature?'),
('chest pain', 'Heart Attack Risk', 'Emergency', 'Call Ambulance immediately. Chew Aspirin if not allergic. Keep patient calm.', 'Is the pain radiating to your left arm?'),
('burn', 'Skin Burn', 'Urgent', 'Run cool water for 20 mins. Do not use ice. Cover with sterile cloth.', 'is the burn area larger than your palm?'),
('cut', 'Bleeding', 'Urgent', 'Apply pressure with clean cloth. Elevate the injury.', 'Is the bleeding heavy?');
