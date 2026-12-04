USE campus_hub;

-- ==========================================
-- 1. فتح جلسة QR بصلاحية 30 ثانية
-- ==========================================
INSERT INTO qr_sessions (schedule_id, course_id, created_by, qr_token, session_date, expires_at, is_active)
VALUES (501101, 401101, 301001, 'QR_30S_CS301_LIVE_01', CURDATE(), DATE_ADD(NOW(), INTERVAL 30 SECOND), TRUE);

-- التحقق من الجلسات السارية (لم تنتهِ صلاحيتها بعد)
SELECT q.id AS qr_session_id, c.name_ar AS course_name, s.session_type, s.room_name,
       q.qr_token, q.expires_at, TIMESTAMPDIFF(SECOND, NOW(), q.expires_at) AS remaining_seconds
FROM qr_sessions q
JOIN courses c ON c.id = q.course_id
JOIN schedules s ON s.id = q.schedule_id
WHERE q.is_active = TRUE AND q.expires_at > NOW();

-- ==========================================
-- 2. تسجيل حضور طالب مع صورة التحقق (فقط إذا كان التوكن سارياً)
-- ==========================================
INSERT INTO attendance_records (qr_session_id, student_id, course_id, verification_photo_url, device_fingerprint, status)
SELECT q.id, 301003, q.course_id, '/uploads/attendance/selfie_301003.jpg', 'DEV_FP_301003', 'present'
FROM qr_sessions q
WHERE q.qr_token = 'QR_30S_CS301_LIVE_01'
  AND q.is_active = TRUE
  AND q.expires_at > NOW();

-- عرض سجل حضور مادة معينة
SELECT a.id AS attendance_id, u.university_code, u.full_name AS student_name,
       c.name_ar AS course_name, a.scanned_at, a.verification_photo_url, a.status
FROM attendance_records a
JOIN users u ON u.id = a.student_id
JOIN courses c ON c.id = a.course_id
WHERE a.course_id = 401101
ORDER BY a.scanned_at DESC;

-- ==========================================
-- 3. تعديل بيانات طالب أو درجاته بواسطة الدكتور مع تسجيل Audit Log
-- ==========================================
UPDATE users
SET full_name = 'محمد أحمد محمد محمود علي'
WHERE id = 301003 AND role = 'student';

INSERT INTO instructor_audit_logs (doctor_id, target_student_id, action_type, field_changed, old_value, new_value)
VALUES (301001, 301003, 'update_student_name', 'full_name', 'محمد أحمد محمد محمود', 'محمد أحمد محمد محمود علي');

UPDATE grades
SET midterm_score = 18.50, practical_score = 19.00, final_score = 52.00, letter_grade = 'A', updated_by = 301001
WHERE student_id = 301003 AND course_id = 401101;

INSERT INTO instructor_audit_logs (doctor_id, target_student_id, action_type, field_changed, old_value, new_value)
VALUES (301001, 301003, 'update_grade', 'total_score', '83.50', '89.50');

-- ==========================================
-- 4. إنشاء إعلان/إشعار تقييم بعد انتهاء محاضرة أو سيكشن + إدخال تقييم (10 أسئلة + مشكلة)
-- ==========================================
INSERT IGNORE INTO session_evaluation_prompts (faculty_id, course_id, schedule_id, session_type, session_date, title, is_active)
SELECT s.faculty_id, s.course_id, s.id, s.session_type, CURDATE(),
       CONCAT('انتهت ', IF(s.session_type = 'lecture', 'محاضرة ', 'سيكشن '), c.name_ar, ' - قيّم الآن'),
       TRUE
FROM schedules s
JOIN courses c ON c.id = s.course_id
WHERE s.id = 501101 AND CURTIME() >= s.end_time;

INSERT INTO session_evaluations (
    prompt_id, faculty_id, course_id, schedule_id, student_id, session_type,
    q1_clarity, q2_organization, q3_pace, q4_interaction, q5_examples,
    q6_materials, q7_time_commitment, q8_room_environment, q9_practical_value, q10_overall_satisfaction,
    problem_description
) VALUES (
    801101, 100101, 401101, 501101, 301006, 'lecture',
    5, 4, 4, 5, 4, 4, 5, 3, 5, 4,
    'الصوت في آخر الصفوف كان محتاج يعلى شوية'
);