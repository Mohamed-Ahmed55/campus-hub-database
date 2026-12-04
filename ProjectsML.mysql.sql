
DROP DATABASE IF EXISTS campus_hub;
CREATE DATABASE campus_hub CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_hub;

SET FOREIGN_KEY_CHECKS = 0;

-- 1. جدول الكليات
CREATE TABLE faculties (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name_ar VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) AUTO_INCREMENT = 100001;

-- 2. جدول المستخدمين (طلاب ودكاترة ومعيدين - باسورد قصير للتجربة)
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

-- 3. جدول الفصول الدراسية
CREATE TABLE semesters (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    is_current BOOLEAN DEFAULT FALSE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL
) AUTO_INCREMENT = 100001;

-- 4. جدول المواد الدراسية (6 مواد لكل كلية = 24 مادة)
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

-- 5. جدول تسجيل الطلاب في المواد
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

-- 6. جدول الجداول الدراسية (محاضرات وسكاشن - مدة كل حصة ساعتين بدون تعارض)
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

-- 7. جدول جلسات الـ QR الذكية (مدتها 30 ثانية)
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

-- 8. جدول سجل الحضور (مع صورة التحقق)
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

-- 9. جدول الدرجات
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

-- 10. جدول سجل تعديلات الدكتور على بيانات الطلاب والدرجات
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

-- 11. جدول المهام الأكاديمية والتكليفات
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

-- 12. جدول تسليمات الطلاب للمهام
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

-- 13. جدول الإعلانات العاجلة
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

-- 14. جدول الفعاليات الجامعية
CREATE TABLE campus_events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NULL,
    title VARCHAR(150) NOT NULL,
    location VARCHAR(120) NOT NULL,
    event_date DATETIME NOT NULL,
    description TEXT NULL,
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE SET NULL
) AUTO_INCREMENT = 100001;

-- 15. جدول تسجيل حضور الفعاليات
CREATE TABLE event_registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT NOT NULL,
    student_id INT NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_event_student (event_id, student_id),
    FOREIGN KEY (event_id) REFERENCES campus_events(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

-- 16. جدول ملاحظات المذاكرة الشخصية
CREATE TABLE study_notes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    content TEXT NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

-- 17. جدول مقياس جاهزية الطالب للامتحان
CREATE TABLE study_readiness (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    readiness_percent TINYINT NOT NULL DEFAULT 0,
    notes VARCHAR(255) NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_readiness (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

-- 18. جدول تقييم وضوح المحاضرات والمواد (الميزة السابقة)
CREATE TABLE course_clarity_ratings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    schedule_id INT NULL,
    clarity_score TINYINT NOT NULL CHECK (clarity_score BETWEEN 1 AND 5),
    feedback_comment VARCHAR(255) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE SET NULL
) AUTO_INCREMENT = 100001;

-- 19. جدول إشعارات/إعلانات التقييم بعد انتهاء المحاضرة أو السيكشن
CREATE TABLE session_evaluation_prompts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id INT NOT NULL,
    course_id INT NOT NULL,
    schedule_id INT NOT NULL,
    session_type ENUM('lecture', 'section') NOT NULL,
    session_date DATE NOT NULL,
    title VARCHAR(150) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_schedule_date (schedule_id, session_date),
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

-- 20. جدول تقييم المحاضرة/السيكشن (5 أسئلة من 1 إلى 5 + فورم كتابة شكوى)
CREATE TABLE session_evaluations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    prompt_id INT NULL,
    faculty_id INT NOT NULL,
    course_id INT NOT NULL,
    schedule_id INT NOT NULL,
    student_id INT NOT NULL,
    session_type ENUM('lecture', 'section') NOT NULL,
    q1_clarity TINYINT NOT NULL CHECK (q1_clarity BETWEEN 1 AND 5),
    q2_organization TINYINT NOT NULL CHECK (q2_organization BETWEEN 1 AND 5),
    q3_interaction TINYINT NOT NULL CHECK (q3_interaction BETWEEN 1 AND 5),
    q4_examples TINYINT NOT NULL CHECK (q4_examples BETWEEN 1 AND 5),
    q5_benefit TINYINT NOT NULL CHECK (q5_benefit BETWEEN 1 AND 5),
    complaint_text TEXT NULL,
    has_complaint BOOLEAN GENERATED ALWAYS AS (
        CASE WHEN complaint_text IS NOT NULL AND TRIM(complaint_text) <> '' THEN TRUE ELSE FALSE END
    ) STORED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_student_schedule_eval (student_id, schedule_id, created_at),
    FOREIGN KEY (prompt_id) REFERENCES session_evaluation_prompts(id) ON DELETE SET NULL,
    FOREIGN KEY (faculty_id) REFERENCES faculties(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) AUTO_INCREMENT = 100001;

SET FOREIGN_KEY_CHECKS = 1;

-- ==========================================
-- البيانات الأولية (Seed Data)
-- ==========================================

-- الكليات الأربع
INSERT INTO faculties (id, code, name_ar, name_en) VALUES
(100101, 'FCI',   'كلية الحاسبات والمعلومات', 'Faculty of Computers and Information'),
(100202, 'PHARM', 'كلية الصيدلة',            'Faculty of Pharmacy'),
(100303, 'PT',    'كلية العلاج الطبيعي',     'Faculty of Physical Therapy'),
(100404, 'DENT',  'كلية طب الأسنان',         'Faculty of Dentistry');

-- الفصول الدراسية
INSERT INTO semesters (id, name, academic_year, is_current, start_date, end_date) VALUES
(200101, 'First Semester 2026/2027',  '2026-2027', TRUE,  '2026-09-20', '2027-01-25'),
(200202, 'Second Semester 2026/2027', '2026-2027', FALSE, '2027-02-10', '2027-06-15');

-- المستخدمون: دكاترة ومعيدين و10 طلاب في كل كلية (باسورد قصير: 1234)
INSERT INTO users (id, faculty_id, university_code, full_name, email, password, role, academic_level) VALUES
-- حاسبات ومعلومات (100101)
(301001, 100101, 'DOC-FCI-01', 'د. أحمد محمود عبد الله',   'dr.ahmed.fci@campus.edu',   '1234', 'doctor',  0),
(301002, 100101, 'TA-FCI-01',  'م. سارة خالد إبراهيم',     'ta.sara.fci@campus.edu',    '1234', 'ta',      0),
(301003, 100101, '202301',     'محمد أحمد محمد محمود',     'mohamed.fci@campus.edu',    '1234', 'student', 3),
(301004, 100101, '202302',     'مصطفى خالد عبد العزيز',    'mostafa.fci@campus.edu',    '1234', 'student', 3),
(301005, 100101, '202303',     'جاسمين طارق حسن',          'jasmin.fci@campus.edu',     '1234', 'student', 3),
(301006, 100101, '202304',     'عمر محمود السيد',          'omar.fci@campus.edu',       '1234', 'student', 3),
(301007, 100101, '202305',     'سلمى إبراهيم علي',         'salma.fci@campus.edu',      '1234', 'student', 3),
(301008, 100101, '202306',     'كريم محمد عبد الفتاح',     'karim.fci@campus.edu',      '1234', 'student', 3),
(301009, 100101, '202307',     'مريم عادل حسين',           'mariam.fci@campus.edu',     '1234', 'student', 3),
(301010, 100101, '202308',     'زياد أشرف مصطفى',         'ziad.fci@campus.edu',       '1234', 'student', 3),
(301011, 100101, '202309',     'آية سامي كمال',            'aya.fci@campus.edu',        '1234', 'student', 3),
(301012, 100101, '202310',     'أدهم طارق عبد الله',       'adham.fci@campus.edu',      '1234', 'student', 3),

-- صيدلة (100202)
(302001, 100202, 'DOC-PHM-01', 'د. منى حسن الشافعي',       'dr.mona.pharm@campus.edu',  '1234', 'doctor',  0),
(302002, 100202, 'TA-PHM-01',  'م. عمر طارق السيد',        'ta.omar.pharm@campus.edu',  '1234', 'ta',      0),
(302003, 100202, '202311',     'نورهان عادل مصطفى',        'nourhan.pharm@campus.edu',  '1234', 'student', 3),
(302004, 100202, '202312',     'أحمد سعيد محمد',           'ahmed.pharm@campus.edu',    '1234', 'student', 3),
(302005, 100202, '202313',     'فاطمة الزهراء حسن',        'fatma.pharm@campus.edu',    '1234', 'student', 3),
(302006, 100202, '202314',     'محمود وليد إبراهيم',       'mahmoud.pharm@campus.edu',  '1234', 'student', 3),
(302007, 100202, '202315',     'دينا خالد محمود',          'dina.pharm@campus.edu',     '1234', 'student', 3),
(302008, 100202, '202316',     'إبراهيم طارق السيد',       'ibrahim.pharm@campus.edu',  '1234', 'student', 3),
(302009, 100202, '202317',     'منة الله سامي علي',        'menna.pharm@campus.edu',    '1234', 'student', 3),
(302010, 100202, '202318',     'عبد الرحمن أشرف زكي',     'abdo.pharm@campus.edu',     '1234', 'student', 3),
(302011, 100202, '202319',     'يارا محمد فتحي',           'yara.pharm@campus.edu',     '1234', 'student', 3),
(302012, 100202, '202320',     'حسام الدين كريم فؤاد',     'hossam.pharm@campus.edu',   '1234', 'student', 3),

-- علاج طبيعي (100303)
(303001, 100303, 'DOC-PT-01',  'د. كريم سامي النجار',      'dr.karim.pt@campus.edu',    '1234', 'doctor',  0),
(303002, 100303, 'TA-PT-01',   'م. ياسمين وليد فؤاد',      'ta.yasmin.pt@campus.edu',   '1234', 'ta',      0),
(303003, 100303, '202321',     'يوسف حسام الدين علي',      'youssef.pt@campus.edu',     '1234', 'student', 2),
(303004, 100303, '202322',     'سارة محمد عبد الله',       'sara.pt@campus.edu',        '1234', 'student', 2),
(303005, 100303, '202323',     'عمر خالد حسن',             'omar.pt@campus.edu',        '1234', 'student', 2),
(303006, 100303, '202324',     'هنا محمود إبراهيم',        'hana.pt@campus.edu',        '1234', 'student', 2),
(303007, 100303, '202325',     'طارق أحمد مصطفى',          'tarek.pt@campus.edu',       '1234', 'student', 2),
(303008, 100303, '202326',     'إسراء سامي السيد',         'esraa.pt@campus.edu',       '1234', 'student', 2),
(303009, 100303, '202327',     'كريم وليد عبد الفتاح',     'karim.pt@campus.edu',       '1234', 'student', 2),
(303010, 100303, '202328',     'روان أشرف محمود',         'rawan.pt@campus.edu',       '1234', 'student', 2),
(303011, 100303, '202329',     'مؤمن طارق حسين',           'moamen.pt@campus.edu',      '1234', 'student', 2),
(303012, 100303, '202330',     'جنى محمد كمال',            'jana.pt@campus.edu',        '1234', 'student', 2),

-- طب أسنان (100404)
(304001, 100404, 'DOC-DNT-01', 'د. طارق عبد الرحمن زكي',   'dr.tarek.dent@campus.edu',  '1234', 'doctor',  0),
(304002, 100404, 'TA-DNT-01',  'م. هاجر أشرف كمال',        'ta.hagar.dent@campus.edu',  '1234', 'ta',      0),
(304003, 100404, '202331',     'علياء محمد فتحي',          'aliaa.dent@campus.edu',     '1234', 'student', 3),
(304004, 100404, '202332',     'أحمد محمود عبد الرحمن',   'ahmed.dent@campus.edu',     '1234', 'student', 3),
(304005, 100404, '202333',     'فريدة خالد علي',           'farida.dent@campus.edu',    '1234', 'student', 3),
(304006, 100404, '202334',     'مصطفى سامي إبراهيم',       'mostafa.dent@campus.edu',   '1234', 'student', 3),
(304007, 100404, '202335',     'ندى حسن محمود',            'nada.dent@campus.edu',      '1234', 'student', 3),
(304008, 100404, '202336',     'كريم طارق السيد',          'karim.dent@campus.edu',     '1234', 'student', 3),
(304009, 100404, '202337',     'ملك وليد مصطفى',           'malak.dent@campus.edu',     '1234', 'student', 3),
(304010, 100404, '202338',     'آدم أشرف عبد الله',        'adam.dent@campus.edu',      '1234', 'student', 3),
(304011, 100404, '202339',     'ليلى محمود زكي',           'layla.dent@campus.edu',     '1234', 'student', 3),
(304012, 100404, '202340',     'عمر محمد فؤاد',            'omar.dent@campus.edu',      '1234', 'student', 3);

-- الـ 24 مادة (6 مواد لكل كلية)
INSERT INTO courses (id, faculty_id, semester_id, course_code, name_ar, name_en, credit_hours, doctor_id) VALUES
(401101, 100101, 200101, 'CS301', 'الذكاء الاصطناعي',          'Artificial Intelligence',       3, 301001),
(401102, 100101, 200101, 'CS302', 'تطوير تطبيقات الموبايل',    'Mobile Application Development',3, 301001),
(401103, 100101, 200101, 'CS303', 'اللغات الصورية ونظرية الحوسبة','Formal Languages & Automata', 3, 301001),
(401104, 100101, 200101, 'CS304', 'هندسة البرمجيات',           'Software Engineering',          3, 301001),
(401105, 100101, 200101, 'CS305', 'معمارية الحاسبات',          'Computer Architecture',         3, 301001),
(401106, 100101, 200101, 'CS306', 'نظم التشغيل',               'Operating Systems',             3, 301001),

(402201, 100202, 200101, 'PH301', 'علم الأدوية الإكلينيكي',    'Clinical Pharmacology',         3, 302001),
(402202, 100202, 200101, 'PH302', 'الصيدلانيات والتصنيع الدوائي','Pharmaceutics & Drug Delivery',3, 302001),
(402203, 100202, 200101, 'PH303', 'الكيمياء الدوائية',         'Medicinal Chemistry',           3, 302001),
(402204, 100202, 200101, 'PH304', 'العقاقير والنباتات الطبية', 'Pharmacognosy',                 2, 302001),
(402205, 100202, 200101, 'PH305', 'الكيمياء الحيوية الإكلينيكية','Clinical Biochemistry',        3, 302001),
(402206, 100202, 200101, 'PH306', 'الميكروبيولوجيا والمناعة',  'Microbiology & Immunology',     3, 302001),

(403301, 100303, 200101, 'PT301', 'التشريح الوظيفي للجهاز الحركي','Musculoskeletal Anatomy',     3, 303001),
(403302, 100303, 200101, 'PT302', 'الميكانيكا الحيوية',         'Biomechanics & Kinesiology',    3, 303001),
(403303, 100303, 200101, 'PT303', 'العلاج الكهربائي والمائي',   'Electrotherapy & Hydrotherapy', 3, 303001),
(403304, 100303, 200101, 'PT304', 'التمرينات العلاجية',         'Therapeutic Exercises',         3, 303001),
(403305, 100303, 200101, 'PT305', 'علاج طبيعي لأمراض الأعصاب',  'Neurological Physical Therapy', 3, 303001),
(403306, 100303, 200101, 'PT306', 'علاج طبيعي لإصابات الملاعب', 'Sports Injuries Rehabilitation',2, 303001),

(404401, 100404, 200101, 'DN301', 'تشريح الأسنان والوجه والفكين','Dental & Oral Anatomy',         3, 304001),
(404402, 100404, 200101, 'DN302', 'خواص المواد الحيوية للأسنان','Dental Biomaterials',           3, 304001),
(404403, 100404, 200101, 'DN303', 'العلاج التحفظي وحشو الأسنان','Operative Dentistry',           3, 304001),
(404404, 100404, 200101, 'DN304', 'الاستعاضة الصناعية المتحركة','Prosthodontics',                3, 304001),
(404405, 100404, 200101, 'DN305', 'باثولوجيا الفم والأسنان',    'Oral Pathology',                3, 304001),
(404406, 100404, 200101, 'DN306', 'جراحة الفم والأسنان',        'Oral & Maxillofacial Surgery',  3, 304001);

-- الجداول الدراسية (محاضرات وسكاشن - كل حصة ساعتين بدون تعارض)
INSERT INTO schedules (id, faculty_id, course_id, instructor_id, session_type, section_group, day_of_week, start_time, end_time, room_name) VALUES
(501101, 100101, 401101, 301001, 'lecture', 'ALL',   'Saturday',  '09:00:00', '11:00:00', 'FCI-Hall-1'),
(501102, 100101, 401101, 301002, 'section', 'Sec-1', 'Saturday',  '11:00:00', '13:00:00', 'FCI-Lab-1'),
(501103, 100101, 401102, 301001, 'lecture', 'ALL',   'Sunday',    '09:00:00', '11:00:00', 'FCI-Hall-1'),
(501104, 100101, 401102, 301002, 'section', 'Sec-1', 'Sunday',    '11:00:00', '13:00:00', 'FCI-Lab-1'),
(501105, 100101, 401103, 301001, 'lecture', 'ALL',   'Monday',    '09:00:00', '11:00:00', 'FCI-Hall-1'),
(501106, 100101, 401103, 301002, 'section', 'Sec-1', 'Monday',    '11:00:00', '13:00:00', 'FCI-Lab-1'),
(501107, 100101, 401104, 301001, 'lecture', 'ALL',   'Tuesday',   '09:00:00', '11:00:00', 'FCI-Hall-1'),
(501108, 100101, 401104, 301002, 'section', 'Sec-1', 'Tuesday',   '11:00:00', '13:00:00', 'FCI-Lab-1'),
(501109, 100101, 401105, 301001, 'lecture', 'ALL',   'Wednesday', '09:00:00', '11:00:00', 'FCI-Hall-1'),
(501110, 100101, 401105, 301002, 'section', 'Sec-1', 'Wednesday', '11:00:00', '13:00:00', 'FCI-Lab-1'),
(501111, 100101, 401106, 301001, 'lecture', 'ALL',   'Thursday',  '09:00:00', '11:00:00', 'FCI-Hall-1'),
(501112, 100101, 401106, 301002, 'section', 'Sec-1', 'Thursday',  '11:00:00', '13:00:00', 'FCI-Lab-1'),

(502201, 100202, 402201, 302001, 'lecture', 'ALL',   'Saturday',  '09:00:00', '11:00:00', 'PHM-Hall-1'),
(502202, 100202, 402201, 302002, 'section', 'Sec-1', 'Saturday',  '11:00:00', '13:00:00', 'PHM-Lab-1'),
(502203, 100202, 402202, 302001, 'lecture', 'ALL',   'Sunday',    '09:00:00', '11:00:00', 'PHM-Hall-1'),
(502204, 100202, 402202, 302002, 'section', 'Sec-1', 'Sunday',    '11:00:00', '13:00:00', 'PHM-Lab-1'),
(502205, 100202, 402203, 302001, 'lecture', 'ALL',   'Monday',    '09:00:00', '11:00:00', 'PHM-Hall-1'),
(502206, 100202, 402203, 302002, 'section', 'Sec-1', 'Monday',    '11:00:00', '13:00:00', 'PHM-Lab-1'),
(502207, 100202, 402204, 302001, 'lecture', 'ALL',   'Tuesday',   '09:00:00', '11:00:00', 'PHM-Hall-1'),
(502208, 100202, 402204, 302002, 'section', 'Sec-1', 'Tuesday',   '11:00:00', '13:00:00', 'PHM-Lab-1'),
(502209, 100202, 402205, 302001, 'lecture', 'ALL',   'Wednesday', '09:00:00', '11:00:00', 'PHM-Hall-1'),
(502210, 100202, 402205, 302002, 'section', 'Sec-1', 'Wednesday', '11:00:00', '13:00:00', 'PHM-Lab-1'),
(502211, 100202, 402206, 302001, 'lecture', 'ALL',   'Thursday',  '09:00:00', '11:00:00', 'PHM-Hall-1'),
(502212, 100202, 402206, 302002, 'section', 'Sec-1', 'Thursday',  '11:00:00', '13:00:00', 'PHM-Lab-1'),

(503301, 100303, 403301, 303001, 'lecture', 'ALL',   'Saturday',  '09:00:00', '11:00:00', 'PT-Hall-1'),
(503302, 100303, 403301, 303002, 'section', 'Sec-1', 'Saturday',  '11:00:00', '13:00:00', 'PT-Lab-1'),
(503303, 100303, 403302, 303001, 'lecture', 'ALL',   'Sunday',    '09:00:00', '11:00:00', 'PT-Hall-1'),
(503304, 100303, 403302, 303002, 'section', 'Sec-1', 'Sunday',    '11:00:00', '13:00:00', 'PT-Lab-1'),
(503305, 100303, 403303, 303001, 'lecture', 'ALL',   'Monday',    '09:00:00', '11:00:00', 'PT-Hall-1'),
(503306, 100303, 403303, 303002, 'section', 'Sec-1', 'Monday',    '11:00:00', '13:00:00', 'PT-Lab-1'),
(503307, 100303, 403304, 303001, 'lecture', 'ALL',   'Tuesday',   '09:00:00', '11:00:00', 'PT-Hall-1'),
(503308, 100303, 403304, 303002, 'section', 'Sec-1', 'Tuesday',   '11:00:00', '13:00:00', 'PT-Lab-1'),
(503309, 100303, 403305, 303001, 'lecture', 'ALL',   'Wednesday', '09:00:00', '11:00:00', 'PT-Hall-1'),
(503310, 100303, 403305, 303002, 'section', 'Sec-1', 'Wednesday', '11:00:00', '13:00:00', 'PT-Lab-1'),
(503311, 100303, 403306, 303001, 'lecture', 'ALL',   'Thursday',  '09:00:00', '11:00:00', 'PT-Hall-1'),
(503312, 100303, 403306, 303002, 'section', 'Sec-1', 'Thursday',  '11:00:00', '13:00:00', 'PT-Lab-1'),

(504401, 100404, 404401, 304001, 'lecture', 'ALL',   'Saturday',  '09:00:00', '11:00:00', 'DNT-Hall-1'),
(504402, 100404, 404401, 304002, 'section', 'Sec-1', 'Saturday',  '11:00:00', '13:00:00', 'DNT-Clinic-1'),
(504403, 100404, 404402, 304001, 'lecture', 'ALL',   'Sunday',    '09:00:00', '11:00:00', 'DNT-Hall-1'),
(504404, 100404, 404402, 304002, 'section', 'Sec-1', 'Sunday',    '11:00:00', '13:00:00', 'DNT-Clinic-1'),
(504405, 100404, 404403, 304001, 'lecture', 'ALL',   'Monday',    '09:00:00', '11:00:00', 'DNT-Hall-1'),
(504406, 100404, 404403, 304002, 'section', 'Sec-1', 'Monday',    '11:00:00', '13:00:00', 'DNT-Clinic-1'),
(504407, 100404, 404404, 304001, 'lecture', 'ALL',   'Tuesday',   '09:00:00', '11:00:00', 'DNT-Hall-1'),
(504408, 100404, 404404, 304002, 'section', 'Sec-1', 'Tuesday',   '11:00:00', '13:00:00', 'DNT-Clinic-1'),
(504409, 100404, 404405, 304001, 'lecture', 'ALL',   'Wednesday', '09:00:00', '11:00:00', 'DNT-Hall-1'),
(504410, 100404, 404405, 304002, 'section', 'Sec-1', 'Wednesday', '11:00:00', '13:00:00', 'DNT-Clinic-1'),
(504411, 100404, 404406, 304001, 'lecture', 'ALL',   'Thursday',  '09:00:00', '11:00:00', 'DNT-Hall-1'),
(504412, 100404, 404406, 304002, 'section', 'Sec-1', 'Thursday',  '11:00:00', '13:00:00', 'DNT-Clinic-1');

-- تسجيل الـ 40 طالب في مواد كلياتهم تلقائياً
INSERT IGNORE INTO enrollments (student_id, course_id, section_group)
SELECT u.id, c.id, 'Sec-1'
FROM users u
JOIN courses c ON c.faculty_id = u.faculty_id
WHERE u.role = 'student';

-- إضافة درجات مبدئية للطلاب في أول مادة بكل كلية
INSERT IGNORE INTO grades (student_id, course_id, midterm_score, practical_score, final_score, letter_grade, updated_by)
SELECT u.id, c.id, 17.50, 18.00, 48.00, 'B+', c.doctor_id
FROM users u
JOIN courses c ON c.faculty_id = u.faculty_id
WHERE u.role = 'student'
  AND c.id IN (401101, 402201, 403301, 404401);

-- إشعارات/إعلانات تقييم تجريبية بعد انتهاء محاضرة وسيكشن
INSERT INTO session_evaluation_prompts (id, faculty_id, course_id, schedule_id, session_type, session_date, title, is_active) VALUES
(801101, 100101, 401101, 501101, 'lecture', CURDATE(), 'انتهت محاضرة الذكاء الاصطناعي - قيّم المحاضرة الآن', TRUE),
(801102, 100101, 401101, 501102, 'section', CURDATE(), 'انتهى سيكشن الذكاء الاصطناعي - قيّم السيكشن الآن', TRUE);

-- تقييمات تجريبية (5 أسئلة + شكوى اختيارية)
INSERT INTO session_evaluations (
    id, prompt_id, faculty_id, course_id, schedule_id, student_id, session_type,
    q1_clarity, q2_organization, q3_interaction, q4_examples, q5_benefit, complaint_text
) VALUES
(901101, 801101, 100101, 401101, 501101, 301003, 'lecture', 5, 4, 5, 4, 5, NULL),
(901102, 801102, 100101, 401101, 501102, 301004, 'section', 3, 3, 4, 3, 3, 'تكييف المعمل كان ضعيف أثناء السيكشن');