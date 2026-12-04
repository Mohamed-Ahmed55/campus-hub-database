CREATE DATABASE IF NOT EXISTS campus_hub CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_hub;

CREATE TABLE faculties (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name_ar VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) AUTO_INCREMENT = 100001;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NOT NULL,
    university_code VARCHAR(30) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(50) NOT NULL,
    role ENUM('student', 'doctor', 'ta') NOT NULL DEFAULT 'student',
    academic_level TINYINT DEFAULT 1,
    avatar_url VARCHAR(255) NULL,
    phone VARCHAR(25) NULL,
    status ENUM('active', 'suspended') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE RESTRICT
) AUTO_INCREMENT = 100001;

CREATE TABLE semesters (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    is_current BOOLEAN DEFAULT FALSE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL
) AUTO_INCREMENT = 100001;

CREATE TABLE courses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NOT NULL,
    semester_id INT NOT NULL,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    name_ar VARCHAR(150) NOT NULL,
    name_en VARCHAR(150) NOT NULL,
    credit_hours TINYINT NOT NULL DEFAULT 3,
    doctor_id INT NOT NULL,
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE CASCADE,
    FOREIGN KEY (semester_id) REFERENCES semesters(id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES users(id) ON DELETE RESTRICT
) AUTO_INCREMENT = 100001;

CREATE TABLE enrollments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    section_group VARCHAR(20) DEFAULT 'Sec-1',
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_student_course (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

CREATE TABLE schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NOT NULL,
    course_id INT NOT NULL,
    instructor_id INT NOT NULL,
    session_type ENUM('lecture', 'section') NOT NULL,
    section_group VARCHAR(20) DEFAULT 'ALL',
    day_of_week ENUM('Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday') NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    room_name VARCHAR(60) NOT NULL,
    UNIQUE KEY uq_room_slot (day_of_week, start_time, room_name),
    UNIQUE KEY uq_instructor_slot (day_of_week, start_time, instructor_id),
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (instructor_id) REFERENCES users(id) ON DELETE RESTRICT
) AUTO_INCREMENT = 100001;

CREATE TABLE qr_sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    schedule_id INT NOT NULL,
    course_id INT NOT NULL,
    created_by INT NOT NULL,
    qr_token VARCHAR(128) NOT NULL UNIQUE,
    qr_image_url LONGTEXT NULL,
    session_date DATE NOT NULL,
    expires_at DATETIME NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_qr_token_exp (qr_token, expires_at),
    FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

CREATE TABLE attendance_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    qr_session_id INT NOT NULL,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    scanned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    verification_photo_url VARCHAR(255) NULL,
    device_fingerprint VARCHAR(120) NULL,
    status ENUM('present', 'late', 'excused') DEFAULT 'present',
    UNIQUE KEY uq_session_student (qr_session_id, student_id),
    FOREIGN KEY (qr_session_id) REFERENCES qr_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

CREATE TABLE grades (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    midterm_score DECIMAL(5,2) DEFAULT 0.00,
    practical_score DECIMAL(5,2) DEFAULT 0.00,
    final_score DECIMAL(5,2) DEFAULT 0.00,
    total_score DECIMAL(5,2) GENERATED ALWAYS AS (midterm_score + practical_score + final_score) STORED,
    letter_grade VARCHAR(5) NULL,
    updated_by INT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_grade_student_course (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL
) AUTO_INCREMENT = 100001;

CREATE TABLE instructor_audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    target_student_id INT NOT NULL,
    action_type ENUM('update_grade', 'update_student_name', 'update_student_info') NOT NULL,
    field_changed VARCHAR(50) NOT NULL,
    old_value TEXT NULL,
    new_value TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (doctor_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (target_student_id) REFERENCES users(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

CREATE TABLE academic_tasks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    created_by INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NULL,
    due_date DATETIME NOT NULL,
    max_points DECIMAL(5,2) DEFAULT 10.00,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

CREATE TABLE task_submissions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    task_id INT NOT NULL,
    student_id INT NOT NULL,
    file_url VARCHAR(255) NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    score DECIMAL(5,2) NULL,
    UNIQUE KEY uq_task_student (task_id, student_id),
    FOREIGN KEY (task_id) REFERENCES academic_tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

CREATE TABLE announcements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NULL,
    author_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    content TEXT NOT NULL,
    priority ENUM('normal', 'urgent') DEFAULT 'normal',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

CREATE TABLE campus_events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NULL,
    title VARCHAR(150) NOT NULL,
    location VARCHAR(120) NOT NULL,
    event_date DATETIME NOT NULL,
    description TEXT NULL,
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE SET NULL
) AUTO_INCREMENT = 100001;

CREATE TABLE event_registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT NOT NULL,
    student_id INT NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_event_student (event_id, student_id),
    FOREIGN KEY (event_id) REFERENCES campus_events(