USE campus_hub;

-- 1. إنشاء جلسة QR جديدة لمدة 30 ثانية (يستدعيها الـ Backend عند ضغط الدكتور على Start QR)
INSERT INTO attendance_sessions (
    course_id,
    instructor_id,
    qr_token,
    duration_seconds,
    created_at,
    expires_at,
    is_active
)
VALUES (
    'MOB303',
    'DOC-704',
    CONCAT('QR-MOB303-', FLOOR(1000 + RAND() * 9000)),
    30,
    NOW(),
    DATE_ADD(NOW(), INTERVAL 30 SECOND),
    TRUE
);

-- 2. إغلاق الجلسات المنتهية تلقائياً (يستدعيها الـ Backend أو Scheduler)
UPDATE attendance_sessions
SET is_active = FALSE
WHERE is_active = TRUE AND expires_at <= NOW();

-- 3. التحقق من صلاحية الـ QR قبل تسجيل الحضور
SELECT
    session_id,
    course_id,
    instructor_id,
    created_at,
    expires_at,
    is_active
FROM attendance_sessions
WHERE qr_token = 'QR-MOB303-9941'
  AND is_active = TRUE
  AND NOW() <= expires_at;

-- 4. تسجيل حضور الطالب إذا كان الـ QR سارياً والطالب مسجل في المادة (وعدم التكرار مضمون بـ UNIQUE(session_id, student_id))
INSERT INTO attendance_records (session_id, student_id, scanned_at, status)
SELECT
    s.session_id,
    '240915',
    NOW(),
    'Present'
FROM attendance_sessions s
JOIN enrollments e
    ON e.course_id = s.course_id AND e.student_id = '240915'
WHERE s.qr_token = 'QR-MOB303-9941'
  AND s.is_active = TRUE
  AND NOW() <= s.expires_at;

-- 5. عرض كشف حضور جلسة معينة
SELECT
    ar.record_id,
    ar.student_id,
    u.full_name AS student_name,
    ar.scanned_at,
    ar.status
FROM attendance_records ar
JOIN users u ON ar.student_id = u.user_id
WHERE ar.session_id = 1
ORDER BY ar.scanned_at ASC;