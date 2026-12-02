DROP DATABASE IF EXISTS campus_hub;
CREATE DATABASE IF NOT EXISTS campus_hub CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_hub;
-- ==========================================
-- 1. جدول الأدوار (Roles)
-- ==========================================
CREATE TABLE roles (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

-- ==========================================
-- 2. جدول المستخدمين (Users) + is_active & is_suspended & pass_code
-- ==========================================
CREATE TABLE users (
    user_id VARCHAR(20) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    pass_code VARCHAR(50) NOT NULL UNIQUE,
    phone VARCHAR(20),
    department VARCHAR(100),
    academic_year INT NULL,
    role_id INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,      -- حالة الحساب نشط أم لا
    is_suspended BOOLEAN DEFAULT FALSE,  -- إيقاف مؤقت للحساب من الأدمن
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

-- ==========================================
-- 3. جدول المواد الستة (Courses)
-- ==========================================
CREATE TABLE courses (
    course_id VARCHAR(20) PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    department VARCHAR(100),
    credit_hours INT DEFAULT 3,
    instructor_id VARCHAR(20) NOT NULL,
    FOREIGN KEY (instructor_id) REFERENCES users(user_id)
);

-- ==========================================
-- 4. جدول تسجيل الطلبة في المواد (Enrollments)
-- ==========================================
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    semester VARCHAR(50) DEFAULT 'Fall 2026',
    FOREIGN KEY (student_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    UNIQUE(student_id, course_id)
);

-- ==========================================
-- 5. جدول الإعلانات (Announcements) + is_urgent
-- ==========================================
CREATE TABLE announcements (
    announcement_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(150) NOT NULL,
    content TEXT NOT NULL,
    course_id VARCHAR(20) NULL,
    author_id VARCHAR(20) NOT NULL,
    is_urgent BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (author_id) REFERENCES users(user_id)
);

-- ==========================================
-- 6. جدول تتبع قراءة الإعلانات (announcement_reads)
-- ==========================================
CREATE TABLE announcement_reads (
    read_id INT PRIMARY KEY AUTO_INCREMENT,
    announcement_id INT NOT NULL,
    user_id VARCHAR(20) NOT NULL,
    is_read BOOLEAN DEFAULT TRUE,
    read_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (announcement_id) REFERENCES announcements(announcement_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    UNIQUE(announcement_id, user_id)
);

-- ==========================================
-- 7. جدول المحاضرات والملفات والتكليفات (Materials) + due_date
-- ==========================================
CREATE TABLE materials (
    material_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id VARCHAR(20) NOT NULL,
    title VARCHAR(150) NOT NULL,
    file_url VARCHAR(255) NOT NULL,
    material_type VARCHAR(50), -- PDF, Link, Assignment
    due_date DATETIME NULL,    -- موعد التسليم لو كان شيت أو تكليف
    uploaded_by VARCHAR(20) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (uploaded_by) REFERENCES users(user_id)
);

-- ==========================================
-- 8. جدول مواعيد المحاضرات (Timetable Slots)
-- ==========================================
CREATE TABLE timetable_slots (
    slot_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id VARCHAR(20) NOT NULL,
    day_of_week VARCHAR(20) NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    room VARCHAR(50) NOT NULL,
    slot_type VARCHAR(20) DEFAULT 'Lecture',
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    CONSTRAINT chk_slot_time CHECK (end_time > start_time)
);

-- ==========================================
-- 9. جدول الدرجات (Grades) + تتبع تعديل الدكتور
-- ==========================================
CREATE TABLE grades (
    grade_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    midterm_score DECIMAL(5,2) DEFAULT 0,
    coursework_score DECIMAL(5,2) DEFAULT 0,
    final_score DECIMAL(5,2) DEFAULT 0,
    total_grade VARCHAR(5),
    updated_by VARCHAR(20) NULL, -- ID الدكتور اللي دخل أو عدل الدرجة
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (updated_by) REFERENCES users(user_id),
    UNIQUE(student_id, course_id)
);

-- ==========================================
-- 10. جدول سجل تعديلات الدكتور على بيانات/درجات الطالب (instructor_student_edits)
-- ==========================================
CREATE TABLE instructor_student_edits (
    edit_id INT PRIMARY KEY AUTO_INCREMENT,
    instructor_id VARCHAR(20) NOT NULL,
    student_id VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NULL,
    field_changed VARCHAR(50) NOT NULL, -- e.g. 'midterm_score', 'academic_year', 'department'
    old_value VARCHAR(255),
    new_value VARCHAR(255),
    edited_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (instructor_id) REFERENCES users(user_id),
    FOREIGN KEY (student_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- ==========================================
-- 11. جدول الفعاليات (Events)
-- ==========================================
CREATE TABLE events (
    event_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    event_date DATETIME NOT NULL,
    location VARCHAR(100) NOT NULL,
    created_by VARCHAR(20) NOT NULL,
    FOREIGN KEY (created_by) REFERENCES users(user_id)
);

-- ==========================================
-- 12. جدول تأكيد حضور الفعاليات (event_rsvps)
-- ==========================================
CREATE TABLE event_rsvps (
    rsvp_id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT NOT NULL,
    user_id VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    ticket_code VARCHAR(50) UNIQUE,
    checked_in_at DATETIME NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    UNIQUE(event_id, user_id),
    CONSTRAINT chk_rsvp_status CHECK (status IN ('going', 'not_going'))
);

-- ==========================================
-- 13. جدول ملاحظات المذاكرة (study_notes)
-- ==========================================
CREATE TABLE study_notes (
    note_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    title VARCHAR(150) NOT NULL,
    content TEXT NOT NULL,
    is_pinned BOOLEAN DEFAULT FALSE,
    is_reviewed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- ==========================================
-- 14. جدول مقياس جاهزية الطالب (study_readiness_logs)
-- ==========================================
CREATE TABLE study_readiness_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    readiness_level INT NOT NULL CHECK (readiness_level BETWEEN 1 AND 5),
    focus_status VARCHAR(50) NOT NULL,
    quick_note TEXT,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- ==========================================
-- 15. جدول تقييم وضوح المادة (course_feedback)
-- ==========================================
CREATE TABLE course_feedback (
    feedback_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    clarity_rating INT NOT NULL CHECK (clarity_rating BETWEEN 1 AND 5),
    suggestion TEXT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- ==========================================
-- 16. جدول جلسات الغياب بالـ QR لمدة 30 ثانية (attendance_sessions)
-- ==========================================
CREATE TABLE attendance_sessions (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id VARCHAR(20) NOT NULL,
    instructor_id VARCHAR(20) NOT NULL,
    qr_token VARCHAR(100) NOT NULL UNIQUE,
    duration_seconds INT NOT NULL DEFAULT 30,
    created_at DATETIME NOT NULL,
    expires_at DATETIME NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (instructor_id) REFERENCES users(user_id),
    CONSTRAINT chk_qr_expiry CHECK (expires_at > created_at)
);

-- ==========================================
-- 17. جدول تسجيل حضور الطلبة بالـ QR (attendance_records)
-- ==========================================
CREATE TABLE attendance_records (
    record_id INT PRIMARY KEY AUTO_INCREMENT,
    session_id INT NOT NULL,
    student_id VARCHAR(20) NOT NULL,
    scanned_at DATETIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Present',
    FOREIGN KEY (session_id) REFERENCES attendance_sessions(session_id),
    FOREIGN KEY (student_id) REFERENCES users(user_id),
    UNIQUE(session_id, student_id),
    CONSTRAINT chk_attendance_status CHECK (status IN ('Present', 'Late', 'Absent'))
);

-- ==========================================
-- الفهارس (Indexes) لتسريع البحث والـ Joins
-- ==========================================
CREATE INDEX idx_users_role ON users(role_id);
CREATE INDEX idx_users_passcode ON users(pass_code);
CREATE INDEX idx_courses_instructor ON courses(instructor_id);
CREATE INDEX idx_announcements_course ON announcements(course_id);
CREATE INDEX idx_materials_course ON materials(course_id);
CREATE INDEX idx_timetable_course ON timetable_slots(course_id);
CREATE INDEX idx_qr_token ON attendance_sessions(qr_token);
CREATE INDEX idx_qr_expires ON attendance_sessions(expires_at);

-- ============================================================================
-- إدخال البيانات (Sample Data) بأرقام IDs مختلفة غير متسلسلة
-- ============================================================================

INSERT INTO roles (role_id, role_name) VALUES 
(1, 'student'),
(2, 'instructor'),
(3, 'admin');

-- الـ 10 أسماء بـ IDs متنوعة تماماً
INSERT INTO users (user_id, full_name, email, password_hash, pass_code, phone, department, academic_year, role_id, is_active, is_suspended) VALUES
('241483', 'أحمد محمود', 'ahmed.mahmoud@su.edu.eg', '$2a$12$hash_241483', 'PASS-83A1', '01011428910', 'Computer Science', 3, 1, TRUE, FALSE),
('240915', 'محمد علي', 'mohamed.ali@su.edu.eg', '$2a$12$hash_240915', 'PASS-15M2', '01129834712', 'Computer Science', 3, 1, TRUE, FALSE),
('242104', 'مصطفى حسن', 'mostafa.hassan@su.edu.eg', '$2a$12$hash_242104', 'PASS-04H3', '01287419023', 'Computer Science', 3, 1, TRUE, FALSE),
('238741', 'يوسف إبراهيم', 'youssef.ibrahim@su.edu.eg', '$2a$12$hash_238741', 'PASS-41Y4', '01550912834', 'Computer Science', 3, 1, TRUE, FALSE),
('243690', 'عمر خالد', 'omar.khaled@su.edu.eg', '$2a$12$hash_243690', 'PASS-90O5', '01098234156', 'Computer Science', 3, 1, TRUE, FALSE),
('239512', 'كريم طارق', 'karim.tarek@su.edu.eg', '$2a$12$hash_239512', 'PASS-12K6', '01140293847', 'Computer Science', 3, 1, TRUE, FALSE),
('244820', 'مريم عادل', 'mariam.adel@su.edu.eg', '$2a$12$hash_244820', 'PASS-20M7', '01209384756', 'Computer Science', 3, 1, TRUE, FALSE),
('241199', 'سلمى هشام', 'salma.hesham@su.edu.eg', '$2a$12$hash_241199', 'PASS-99S8', '01067584932', 'Computer Science', 3, 1, TRUE, FALSE),
('DOC-704', 'د. هدى منصور', 'dr.hoda.mansour@su.edu.eg', '$2a$12$hash_doc704', 'PASS-DOC704', '01005544332', 'Computer Science', NULL, 2, TRUE, FALSE),
('ADM-901', 'أدمن النظام', 'admin.system@su.edu.eg', '$2a$12$hash_adm901', 'PASS-ADM901', '01009988776', 'IT Administration', NULL, 3, TRUE, FALSE);

-- المواد الستة المطلوبة
INSERT INTO courses (course_id, course_name, course_code, department, credit_hours, instructor_id) VALUES
('AI301', 'Artificial Intelligence', 'CS301', 'Computer Science', 3, 'DOC-704'),
('MOB303', 'Mobile Application', 'CS303', 'Computer Science', 3, 'DOC-704'),
('FL302', 'Formal Language', 'CS302', 'Computer Science', 3, 'DOC-704'),
('SE304', 'Software Engineering', 'CS304', 'Computer Science', 3, 'DOC-704'),
('ARC305', 'Architecture', 'CS305', 'Computer Science', 3, 'DOC-704'),
('OS306', 'Operating System', 'CS306', 'Computer Science', 3, 'DOC-704');

-- تسجيل الطلبة في المواد
INSERT INTO enrollments (student_id, course_id) VALUES
('241483', 'AI301'), ('241483', 'MOB303'), ('241483', 'FL302'),
('241483', 'SE304'), ('241483', 'ARC305'), ('241483', 'OS306'),
('240915', 'AI301'), ('240915', 'MOB303'), ('240915', 'FL302'),
('240915', 'SE304'), ('240915', 'ARC305'), ('240915', 'OS306'),
('242104', 'MOB303'), ('242104', 'AI301'), ('242104', 'OS306'),
('238741', 'SE304'), ('238741', 'ARC305'), ('238741', 'FL302');

-- الإعلانات
INSERT INTO announcements (title, content, course_id, author_id, is_urgent) VALUES
('تسليم مشروع Mobile Application', 'آخر موعد لتسليم مشروع Campus Hub وملف الداتابيز الأسبوع القادم.', 'MOB303', 'DOC-704', TRUE),
('تعديل درجات الميدتيرم', 'تم تحديث درجات الميدتيرم لمادة الذكاء الاصطناعي، يرجى المراجعة.', 'AI301', 'DOC-704', TRUE),
('تحديث مواعيد المعامل', 'تم اعتماد مواعيد معامل الفصل الدراسي الحالي.', NULL, 'ADM-901', FALSE);

-- حالة قراءة الإعلانات
INSERT INTO announcement_reads (announcement_id, user_id, is_read) VALUES
(1, '241483', TRUE),
(1, '240915', TRUE),
(2, '241483', TRUE);

-- الملفات والمحاضرات + مواعيد تسليم الشيتات (due_date)
INSERT INTO materials (course_id, title, file_url, material_type, due_date, uploaded_by) VALUES
('AI301', 'Lecture 1 - Search Algorithms', 'https://campus.su.edu.eg/materials/ai_1.pdf', 'PDF', NULL, 'DOC-704'),
('AI301', 'Sheet 1 - A* & BFS Problems', 'https://campus.su.edu.eg/materials/ai_sheet1.pdf', 'Assignment', '2026-12-10 23:59:00', 'DOC-704'),
('MOB303', 'Lecture 1 - Jetpack Compose & MVVM', 'https://campus.su.edu.eg/materials/mob_1.pdf', 'PDF', NULL, 'DOC-704'),
('MOB303', 'Project Deliverable - Campus Hub App', 'https://campus.su.edu.eg/materials/mob_proj.pdf', 'Assignment', '2026-12-18 23:59:00', 'DOC-704'),
('FL302', 'Lecture 1 - Deterministic Finite Automata', 'https://campus.su.edu.eg/materials/fl_1.pdf', 'PDF', NULL, 'DOC-704'),
('SE304', 'Lecture 1 - Software Process Models', 'https://campus.su.edu.eg/materials/se_1.pdf', 'PDF', NULL, 'DOC-704'),
('ARC305', 'Lecture 1 - Computer Architecture Basics', 'https://campus.su.edu.eg/materials/arc_1.pdf', 'PDF', NULL, 'DOC-704'),
('OS306', 'Lecture 1 - Processes & Scheduling', 'https://campus.su.edu.eg/materials/os_1.pdf', 'PDF', NULL, 'DOC-704');

-- الجدول الأسبوعي
INSERT INTO timetable_slots (course_id, day_of_week, start_time, end_time, room, slot_type) VALUES
('AI301', 'Sunday', '09:00:00', '11:00:00', 'Hall A', 'Lecture'),
('MOB303', 'Sunday', '11:30:00', '13:30:00', 'Lab 1', 'Lab'),
('FL302', 'Monday', '09:00:00', '11:00:00', 'Hall B', 'Lecture'),
('SE304', 'Tuesday', '10:00:00', '12:00:00', 'Hall A', 'Lecture'),
('ARC305', 'Wednesday', '09:00:00', '11:00:00', 'Hall C', 'Lecture'),
('OS306', 'Thursday', '11:00:00', '13:00:00', 'Lab 3', 'Lab');

-- الدرجات (محدثة بواسطة الدكتورة DOC-704)
INSERT INTO grades (student_id, course_id, midterm_score, coursework_score, final_score, total_grade, updated_by) VALUES
('241483', 'AI301', 19.0, 19.0, 54.0, 'A', 'DOC-704'),
('241483', 'MOB303', 19.5, 20.0, 56.5, 'A+', 'DOC-704'),
('241483', 'FL302', 16.5, 17.5, 50.0, 'B+', 'DOC-704'),
('241483', 'SE304', 18.0, 18.5, 53.5, 'A', 'DOC-704'),
('241483', 'ARC305', 17.0, 18.0, 51.0, 'B+', 'DOC-704'),
('241483', 'OS306', 18.5, 19.0, 55.0, 'A', 'DOC-704');

-- سجل تعديلات الدكتورة على بيانات/درجات الطالب (مثال لتعديل الميدتيرم)
INSERT INTO instructor_student_edits (instructor_id, student_id, course_id, field_changed, old_value, new_value) VALUES
('DOC-704', '241483', 'AI301', 'midterm_score', '17.0', '19.0');

-- الفعاليات وتأكيد الحضور
INSERT INTO events (title, description, event_date, location, created_by) VALUES
('ICPC University Hackathon', 'مسابقة البرمجة التنافسية لطلاب كلية الحاسبات والمعلومات', '2026-12-15 10:00:00', 'Main Hall', 'ADM-901');

INSERT INTO event_rsvps (event_id, user_id, status, ticket_code, checked_in_at) VALUES
(1, '241483', 'going', 'TKT-83A1', '2026-12-15 09:45:00'),
(1, '240915', 'going', 'TKT-15M2', NULL);

-- الجداول الثلاثة الإضافية
INSERT INTO study_notes (student_id, course_id, title, content, is_pinned, is_reviewed) VALUES
('241483', 'MOB303', 'مراجعة Retrofit & Room', 'تجهيز الـ API والـ Offline Cache', TRUE, TRUE),
('241483', 'FL302', 'مراجعة Automata', 'حل مسائل DFA و NFA', TRUE, FALSE);

INSERT INTO study_readiness_logs (student_id, course_id, readiness_level, focus_status, quick_note) VALUES
('241483', 'AI301', 5, 'High Focus', 'جاهز للمحاضرة'),
('241483', 'OS306', 4, 'Good', 'مراجعة الـ Threads والـ Deadlocks');

INSERT INTO course_feedback (student_id, course_id, clarity_rating, suggestion) VALUES
('241483', 'MOB303', 5, 'الشرح واضح جداً ومفيد'),
('241483', 'ARC305', 4, 'إضافة أمثلة تطبيقية أكثر');

-- جلسات وتسجيل الغياب بالـ QR (30 ثانية)
INSERT INTO attendance_sessions (course_id, instructor_id, qr_token, duration_seconds, created_at, expires_at, is_active) VALUES
('MOB303', 'DOC-704', 'QR-MOB303-9941', 30, '2026-12-02 11:30:00', '2026-12-02 11:30:30', FALSE),
('AI301', 'DOC-704', 'QR-AI301-7720', 30, '2026-12-02 09:05:00', '2026-12-02 09:05:30', FALSE);

INSERT INTO attendance_records (session_id, student_id, scanned_at, status) VALUES
(1, '241483', '2026-12-02 11:30:10', 'Present'),
(1, '240915', '2026-12-02 11:30:18', 'Present'),
(1, '242104', '2026-12-02 11:30:25', 'Present'),
(2, '241483', '2026-12-02 09:05:12', 'Present'),
(2, '240915', '2026-12-02 09:05:27', 'Present');