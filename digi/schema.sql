-- Digital Health Service Platform - Database Schema

-- Users table (patients, doctors, admins)
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL CHECK(role IN ('patient', 'doctor', 'admin')),
    profile_image TEXT DEFAULT 'default.png',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Hospitals table
CREATE TABLE IF NOT EXISTS hospitals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    address TEXT,
    phone TEXT,
    email TEXT,
    departments TEXT,
    working_hours TEXT,
    emergency_contact TEXT,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Doctors table
CREATE TABLE IF NOT EXISTS doctors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    specialization TEXT NOT NULL,
    experience_years INTEGER DEFAULT 0,
    qualification TEXT,
    availability TEXT DEFAULT 'Mon-Fri 9AM-5PM',
    consultation_fee REAL DEFAULT 0,
    hospital_id INTEGER,
    bio TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (hospital_id) REFERENCES hospitals(id)
);

-- Patients table
CREATE TABLE IF NOT EXISTS patients (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    date_of_birth TEXT,
    gender TEXT,
    blood_group TEXT,
    address TEXT,
    emergency_contact TEXT,
    allergies TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Appointments table
CREATE TABLE IF NOT EXISTS appointments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER NOT NULL,
    doctor_id INTEGER NOT NULL,
    appointment_date TEXT NOT NULL,
    appointment_time TEXT NOT NULL,
    status TEXT DEFAULT 'pending' CHECK(status IN ('pending', 'confirmed', 'completed', 'cancelled')),
    reason TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- Medical Records table
CREATE TABLE IF NOT EXISTS medical_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER NOT NULL,
    doctor_id INTEGER,
    record_type TEXT NOT NULL CHECK(record_type IN ('prescription', 'report', 'history')),
    title TEXT NOT NULL,
    content TEXT,
    diagnosis TEXT,
    medications TEXT,
    record_date TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT DEFAULT 'info' CHECK(type IN ('reminder', 'alert', 'info', 'appointment')),
    is_read INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Seed data: Default hospital
INSERT OR IGNORE INTO hospitals (id, name, address, phone, email, departments, working_hours, emergency_contact, description)
VALUES (
    1,
    'MedCare General Hospital',
    '123 Healthcare Avenue, Medical District, Metro City - 500001',
    '+91 1800-123-4567',
    'info@medcarehospital.com',
    'Cardiology, Neurology, Orthopedics, Pediatrics, Dermatology, General Medicine, ENT, Ophthalmology, Gynecology, Psychiatry',
    'Monday - Saturday: 8:00 AM - 10:00 PM | Sunday: 9:00 AM - 2:00 PM',
    '+91 1800-999-0000',
    'MedCare General Hospital is a state-of-the-art multi-specialty hospital committed to providing world-class healthcare services. With over 200 beds and cutting-edge medical technology, we ensure the best patient care experience.'
);

-- Seed data: Admin user (password: admin123)
INSERT OR IGNORE INTO users (id, name, email, phone, password_hash, role)
VALUES (
    1,
    'Admin',
    'admin@medcare.com',
    '+91 9999999999',
    'scrypt:32768:8:1$salt$hashedpassword',
    'admin'
);

-- Seed data: Sample doctors
INSERT OR IGNORE INTO users (id, name, email, phone, password_hash, role)
VALUES
    (2, 'Dr. Priya Sharma', 'priya.sharma@medcare.com', '+91 9876543210', 'scrypt:32768:8:1$salt$hashedpassword', 'doctor'),
    (3, 'Dr. Rajesh Kumar', 'rajesh.kumar@medcare.com', '+91 9876543211', 'scrypt:32768:8:1$salt$hashedpassword', 'doctor'),
    (4, 'Dr. Anita Desai', 'anita.desai@medcare.com', '+91 9876543212', 'scrypt:32768:8:1$salt$hashedpassword', 'doctor'),
    (5, 'Dr. Vikram Patel', 'vikram.patel@medcare.com', '+91 9876543213', 'scrypt:32768:8:1$salt$hashedpassword', 'doctor'),
    (6, 'Dr. Meera Nair', 'meera.nair@medcare.com', '+91 9876543214', 'scrypt:32768:8:1$salt$hashedpassword', 'doctor'),
    (7, 'Dr. Suresh Reddy', 'suresh.reddy@medcare.com', '+91 9876543215', 'scrypt:32768:8:1$salt$hashedpassword', 'doctor');

INSERT OR IGNORE INTO doctors (id, user_id, specialization, experience_years, qualification, availability, consultation_fee, hospital_id, bio)
VALUES
    (1, 2, 'Cardiology', 15, 'MD, DM (Cardiology)', 'Mon-Fri 9AM-1PM', 1500, 1, 'Renowned cardiologist with 15 years of experience in interventional cardiology and cardiac care.'),
    (2, 3, 'Neurology', 12, 'MD, DM (Neurology)', 'Mon-Sat 10AM-4PM', 1200, 1, 'Specialist in neurological disorders with expertise in stroke management and epilepsy treatment.'),
    (3, 4, 'Pediatrics', 10, 'MD (Pediatrics)', 'Mon-Fri 9AM-5PM', 800, 1, 'Dedicated pediatrician focused on child health, immunization, and developmental assessments.'),
    (4, 5, 'Orthopedics', 18, 'MS (Orthopedics)', 'Mon-Sat 8AM-2PM', 1000, 1, 'Expert orthopedic surgeon specializing in joint replacements and sports injuries.'),
    (5, 6, 'Dermatology', 8, 'MD (Dermatology)', 'Tue-Sat 11AM-6PM', 900, 1, 'Skin care specialist with experience in cosmetic dermatology and skin disorder treatments.'),
    (6, 7, 'General Medicine', 20, 'MD (General Medicine)', 'Mon-Sat 9AM-5PM', 600, 1, 'Senior physician with extensive experience in internal medicine and preventive healthcare.');

-- Seed data: Sample patient
INSERT OR IGNORE INTO users (id, name, email, phone, password_hash, role)
VALUES (8, 'Rahul Verma', 'rahul@example.com', '+91 9876543220', 'scrypt:32768:8:1$salt$hashedpassword', 'patient');

INSERT OR IGNORE INTO patients (id, user_id, date_of_birth, gender, blood_group, address, emergency_contact)
VALUES (1, 8, '1990-05-15', 'Male', 'B+', '456 Park Street, Metro City', '+91 9876543221');
