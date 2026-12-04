erDiagram
    FACULTIES ||--o{ USERS : has_members
    FACULTIES ||--o{ COURSES : offers_courses
    FACULTIES ||--o{ SCHEDULES : has_schedules
    FACULTIES ||--o{ ANNOUNCEMENTS : posts_announcements
    FACULTIES ||--o{ CAMPUS_EVENTS : hosts_events
    FACULTIES ||--o{ SESSION_EVALUATION_PROMPTS : triggers_prompts
    FACULTIES ||--o{ SESSION_EVALUATIONS : collects_evaluations

    SEMESTERS ||--o{ COURSES : runs_in_semester

    USERS ||--o{ COURSES : teaches_course
    USERS ||--o{ ENROLLMENTS : enrolls_in_course
    USERS ||--o{ SCHEDULES : instructs_session
    USERS ||--o{ QR_SESSIONS : opens_qr_session
    USERS ||--o{ ATTENDANCE_RECORDS : marks_attendance
    USERS ||--o{ GRADES : receives_grade
    USERS ||--o{ GRADES : modifies_grade
    USERS ||--o{ INSTRUCTOR_AUDIT_LOGS : logs_instructor_action
    USERS ||--o{ INSTRUCTOR_AUDIT_LOGS : affected_student
    USERS ||--o{ ACADEMIC_TASKS : creates_task
    USERS ||--o{ TASK_SUBMISSIONS : submits_task
    USERS ||--o{ ANNOUNCEMENTS : writes_announcement
    USERS ||--o{ EVENT_REGISTRATIONS : registers_for_event
    USERS ||--o{ STUDY_NOTES : saves_study_note
    USERS ||--o{ STUDY_READINESS : updates_readiness
    USERS ||--o{ SESSION_EVALUATIONS : submits_evaluation

    COURSES ||--o{ ENROLLMENTS : enrolled_students
    COURSES ||--o{ SCHEDULES : scheduled_sessions
    COURSES ||--o{ QR_SESSIONS : session_qr_codes
    COURSES ||--o{ ATTENDANCE_RECORDS : course_attendance
    COURSES ||--o{ GRADES : course_grades
    COURSES ||--o{ ACADEMIC_TASKS : course_tasks
    COURSES ||--o{ STUDY_NOTES : note_course
    COURSES ||--o{ STUDY_READINESS : readiness_course
    COURSES ||--o{ SESSION_EVALUATION_PROMPTS : course_eval_prompts
    COURSES ||--o{ SESSION_EVALUATIONS : course_evaluations

    SCHEDULES ||--o{ QR_SESSIONS : slot_qr_session
    SCHEDULES ||--o{ SESSION_EVALUATION_PROMPTS : slot_eval_prompt
    SCHEDULES ||--o{ SESSION_EVALUATIONS : slot_evaluation

    SESSION_EVALUATION_PROMPTS ||--o{ SESSION_EVALUATIONS : prompt_responses
    QR_SESSIONS ||--o{ ATTENDANCE_RECORDS : qr_scans
    ACADEMIC_TASKS ||--o{ TASK_SUBMISSIONS : task_files
    CAMPUS_EVENTS ||--o{ EVENT_REGISTRATIONS : event_attendees

    FACULTIES {
        int id PK
        string code
        string name_ar
        string name_en
        timestamp created_at
    }

    USERS {
        int id PK
        int faculty_id FK
        string university_code
        string full_name
        string email
        string password
        enum role
        tinyint academic_level
        string avatar_url
        string phone
        enum status
        timestamp created_at
        timestamp updated_at
    }

    SEMESTERS {
        int id PK
        string name
        string academic_year
        boolean is_current
        date start_date
        date end_date
    }

    COURSES {
        int id PK
        int faculty_id FK
        int semester_id FK
        string course_code
        string name_ar
        string name_en
        tinyint credit_hours
        int doctor_id FK
    }

    ENROLLMENTS {
        int id PK
        int student_id FK
        int course_id FK
        string section_group
        timestamp enrolled_at
    }

    SCHEDULES {
        int id PK
        int faculty_id FK
        int course_id FK
        int instructor_id FK
        enum session_type
        string section_group
        enum day_of_week
        time start_time
        time end_time
        string room_name
    }

    QR_SESSIONS {
        int id PK
        int schedule_id FK
        int course_id FK
        int created_by FK
        string qr_token
        text qr_image_url
        date session_date
        datetime expires_at
        boolean is_active
        timestamp created_at
    }

    ATTENDANCE_RECORDS {
        int id PK
        int qr_session_id FK
        int student_id FK
        int course_id FK
        datetime scanned_at
        string verification_photo_url
        string device_fingerprint
        enum status
    }

    GRADES {
        int id PK
        int student_id FK
        int course_id FK
        decimal midterm_score
        decimal practical_score
        decimal final_score
        decimal total_score
        string letter_grade
        int updated_by FK
        timestamp updated_at
    }

    INSTRUCTOR_AUDIT_LOGS {
        int id PK
        int doctor_id FK
        int target_student_id FK
        enum action_type
        string field_changed
        text old_value
        text new_value
        timestamp created_at
    }

    ACADEMIC_TASKS {
        int id PK
        int course_id FK
        int created_by FK
        string title
        text description
        datetime due_date
        decimal max_points
    }

    TASK_SUBMISSIONS {
        int id PK
        int task_id FK
        int student_id FK
        string file_url
        timestamp submitted_at
        decimal score
    }

    ANNOUNCEMENTS {
        int id PK
        int faculty_id FK
        int author_id FK
        string title
        text content
        enum priority
        timestamp created_at
    }

    CAMPUS_EVENTS {
        int id PK
        int faculty_id FK
        string title
        string location
        datetime event_date
        text description
    }

    EVENT_REGISTRATIONS {
        int id PK
        int event_id FK
        int student_id FK
        timestamp registered_at
    }

    STUDY_NOTES {
        int id PK
        int student_id FK
        int course_id FK
        string title
        text content
        timestamp updated_at
    }

    STUDY_READINESS {
        int id PK
        int student_id FK
        int course_id FK
        tinyint readiness_percent
        string notes
        timestamp updated_at
    }

    SESSION_EVALUATION_PROMPTS {
        int id PK
        int faculty_id FK
        int course_id FK
        int schedule_id FK
        enum session_type
        date session_date
        string title
        boolean is_active
        timestamp created_at
    }

    SESSION_EVALUATIONS {
        int id PK
        int prompt_id FK
        int faculty_id FK
        int course_id FK
        int schedule_id FK
        int student_id FK
        enum session_type
        tinyint q1_clarity
        tinyint q2_organization
        tinyint q3_pace
        tinyint q4_interaction
        tinyint q5_examples
        tinyint q6_materials
        tinyint q7_time_commitment
        tinyint q8_room_environment
        tinyint q9_practical_value
        tinyint q10_overall_satisfaction
        text problem_description
        boolean has_problem
        timestamp created_at
    }