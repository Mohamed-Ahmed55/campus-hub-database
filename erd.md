```mermaid
erDiagram
    ROLES ||--o{ USERS : assigns
    USERS ||--o{ COURSES : instructs
    USERS ||--o{ ENROLLMENTS : enrolls
    COURSES ||--o{ ENROLLMENTS : includes
    COURSES ||--o{ ANNOUNCEMENTS : scopes
    USERS ||--o{ ANNOUNCEMENTS : authors
    ANNOUNCEMENTS ||--o{ ANNOUNCEMENT_READS : tracked_in
    USERS ||--o{ ANNOUNCEMENT_READS : reads
    COURSES ||--o{ MATERIALS : provides
    USERS ||--o{ MATERIALS : uploads
    COURSES ||--o{ TIMETABLE_SLOTS : scheduled_in
    USERS ||--o{ GRADES : earns
    COURSES ||--o{ GRADES : grades
    USERS ||--o{ GRADES : updates_grade
    USERS ||--o{ INSTRUCTOR_STUDENT_EDITS : edits_as_instructor
    USERS ||--o{ INSTRUCTOR_STUDENT_EDITS : affected_as_student
    COURSES ||--o{ INSTRUCTOR_STUDENT_EDITS : relates_to
    USERS ||--o{ EVENTS : creates
    EVENTS ||--o{ EVENT_RSVPS : receives
    USERS ||--o{ EVENT_RSVPS : submits
    USERS ||--o{ STUDY_NOTES : writes
    COURSES ||--o{ STUDY_NOTES : covers
    USERS ||--o{ STUDY_READINESS_LOGS : logs
    COURSES ||--o{ STUDY_READINESS_LOGS : targets
    USERS ||--o{ COURSE_FEEDBACK : gives
    COURSES ||--o{ COURSE_FEEDBACK : evaluated_by
    COURSES ||--o{ ATTENDANCE_SESSIONS : runs
    USERS ||--o{ ATTENDANCE_SESSIONS : starts
    ATTENDANCE_SESSIONS ||--o{ ATTENDANCE_RECORDS : logs
    USERS ||--o{ ATTENDANCE_RECORDS : attends

    ROLES {
        int role_id PK
        varchar role_name UK
    }

    USERS {
        varchar user_id PK
        varchar full_name
        varchar email UK
        varchar password_hash
        varchar pass_code UK
        varchar phone
        varchar department
        int academic_year
        int role_id FK
        boolean is_active
        boolean is_suspended
    }

    COURSES {
        varchar course_id PK
        varchar course_name
        varchar course_code UK
        varchar department
        int credit_hours
        varchar instructor_id FK
    }

    ENROLLMENTS {
        int enrollment_id PK
        varchar student_id FK
        varchar course_id FK
        varchar semester
    }

    ANNOUNCEMENTS {
        int announcement_id PK
        varchar title
        text content
        varchar course_id FK
        varchar author_id FK
        boolean is_urgent
    }

    ANNOUNCEMENT_READS {
        int read_id PK
        int announcement_id FK
        varchar user_id FK
        boolean is_read
    }

    MATERIALS {
        int material_id PK
        varchar course_id FK
        varchar title
        varchar file_url
        varchar material_type
        datetime due_date
        varchar uploaded_by FK
    }

    TIMETABLE_SLOTS {
        int slot_id PK
        varchar course_id FK
        varchar day_of_week
        time start_time
        time end_time
        varchar room
        varchar slot_type
    }

    GRADES {
        int grade_id PK
        varchar student_id FK
        varchar course_id FK
        decimal midterm_score
        decimal coursework_score
        decimal final_score
        varchar total_grade
        varchar updated_by FK
    }

    INSTRUCTOR_STUDENT_EDITS {
        int edit_id PK
        varchar instructor_id FK
        varchar student_id FK
        varchar course_id FK
        varchar field_changed
        varchar old_value
        varchar new_value
    }

    EVENTS {
        int event_id PK
        varchar title
        text description
        datetime event_date
        varchar location
        varchar created_by FK
    }

    EVENT_RSVPS {
        int rsvp_id PK
        int event_id FK
        varchar user_id FK
        varchar status
        varchar ticket_code UK
        datetime checked_in_at
    }

    STUDY_NOTES {
        int note_id PK
        varchar student_id FK
        varchar course_id FK
        varchar title
        text content
        boolean is_pinned
        boolean is_reviewed
    }

    STUDY_READINESS_LOGS {
        int log_id PK
        varchar student_id FK
        varchar course_id FK
        int readiness_level
        varchar focus_status
        text quick_note
    }

    COURSE_FEEDBACK {
        int feedback_id PK
        varchar student_id FK
        varchar course_id FK
        int clarity_rating
        text suggestion
    }

    ATTENDANCE_SESSIONS {
        int session_id PK
        varchar course_id FK
        varchar instructor_id FK
        varchar qr_token UK
        int duration_seconds
        datetime created_at
        datetime expires_at
        boolean is_active
    }

    ATTENDANCE_RECORDS {
        int record_id PK
        int session_id FK
        varchar student_id FK
        datetime scanned_at
        varchar status
    }
```