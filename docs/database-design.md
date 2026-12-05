# Database Design Documentation

**Project:** Virtual Reality Therapy Sessions — Connected VR Mental Health Platform  
**Target RDBMS:** MySQL 8.x (primary production target) / H2 2.2+ in MySQL compatibility mode (zero-setup embedded fallback)  
**Schema Source:** [`schema.sql`](../schema.sql) (19 tables, 5 explicit secondary indexes)

---

## 1. Architecture Overview

The relational schema models a multi-role clinical VR exposure therapy platform supporting **Therapists**, **Patients**, and **Administrators**. All primary keys use surrogate `BIGINT AUTO_INCREMENT` columns (`id`), referential integrity is enforced with explicit `FOREIGN KEY` constraints (`ON DELETE CASCADE` for child clinical records and `ON DELETE SET NULL` for preserved audit/template history), and all passwords use BCrypt hashing (`users.password`).

### Domain Grouping (19 Tables)

| Domain | Tables |
| :--- | :--- |
| **Identity & Access** | `users` |
| **Clinical Planning & Templates** | `therapy_sessions`, `therapy_plans`, `exposure_levels`, `session_assignments` |
| **Live VR Execution & Telemetry** | `vr_devices`, `live_sessions`, `telemetry_samples`, `session_results`, `feedbacks` |
| **Patient CBT & Engagement** | `mood_entries`, `thought_records`, `homework`, `badges` |
| **Communication & Support** | `messages`, `support_tickets`, `ticket_replies` |
| **Administration & Governance** | `system_settings`, `audit_logs` |

---

## 2. Table Definitions

### 1. `users`
**Purpose:** Stores patient, therapist, and administrator accounts along with authentication credentials and role-specific clinical profile attributes.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Unique user identifier |
| `username` | `VARCHAR(50)` | `NOT NULL`, **UK** | Login handle |
| `password` | `VARCHAR(255)` | `NOT NULL` | BCrypt hash (`$2a$10$...`) |
| `full_name` | `VARCHAR(100)` | `NOT NULL` | Display name |
| `email` | `VARCHAR(100)` | `NOT NULL`, **UK** | Contact email |
| `role` | `VARCHAR(20)` | `NOT NULL` | `ADMIN`, `THERAPIST`, or `PATIENT` |
| `active` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` | Account enabled flag |
| `phone` | `VARCHAR(30)` | Nullable | Contact phone number |
| `clinical_bio_or_notes` | `TEXT` | Nullable | Therapist bio or patient clinical notes |
| `assigned_therapist_id` | `BIGINT` | Logical ref -> `users(id)` | Primary therapist assigned to a patient |
| `emergency_contact` | `VARCHAR(150)` | Nullable | Patient emergency contact |
| `baseline_anxiety` | `INT` | `DEFAULT 5` | Initial patient anxiety baseline (1–10) |
| `license_number` | `VARCHAR(100)` | Nullable | Therapist clinical license ID |
| `specialization` | `VARCHAR(100)` | Nullable | Therapist specialization |
| `department` | `VARCHAR(100)` | Nullable | Clinical department |
| `created_at` | `TIMESTAMP` | Audit timestamp | Account creation time |
| `updated_at` | `TIMESTAMP` | Audit timestamp | Last profile update |

**Indexes:** `idx_users_role(role)`

---

### 2. `therapy_sessions`
**Purpose:** Stores reusable VR exposure therapy scene templates, default environment presets, audio/breathing toggles, and clinical guidance.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Session template ID |
| `title` | `VARCHAR(150)` | `NOT NULL` | Human-readable template name |
| `condition_type` | `VARCHAR(50)` | `NOT NULL` | Target phobia/condition (`ANXIETY`, `PTSD`, `PHOBIA`, `DEPRESSION`, `STRESS`, `INSOMNIA`) |
| `vr_environment` | `VARCHAR(50)` | `NOT NULL` | Default WebXR scene identifier |
| `default_duration_minutes` | `INT` | `NOT NULL DEFAULT 15` | Planned duration in minutes |
| `intensity_level` | `INT` | `NOT NULL DEFAULT 1` | Exposure intensity level (1–5) |
| `audio_enabled` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` | Ambient audio enabled by default |
| `guided_breathing_enabled` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` | Breathing pacer enabled by default |
| `therapist_notes` | `TEXT` | Nullable | Clinical protocol instructions |
| `config_json` | `TEXT` | Nullable | Extended JSON scene configuration |
| `created_by` | `BIGINT` | **FK** -> `users(id)` (`ON DELETE SET NULL`) | Authoring therapist |
| `created_at` | `TIMESTAMP` | Audit timestamp | Creation timestamp |
| `updated_at` | `TIMESTAMP` | Audit timestamp | Last update timestamp |

**Indexes:** `idx_sessions_condition(condition_type)`

---

### 3. `therapy_plans`
**Purpose:** Defines structured multi-week exposure therapy treatment plans connecting a patient and a supervising therapist.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Treatment plan ID |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Target patient |
| `therapist_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Supervising therapist |
| `title` | `VARCHAR(150)` | `NOT NULL` | Plan title |
| `condition_type` | `VARCHAR(50)` | `NOT NULL` | Primary clinical focus |
| `total_weeks` | `INT` | `NOT NULL DEFAULT 4` | Planned duration in weeks |
| `status` | `VARCHAR(30)` | `NOT NULL DEFAULT 'ACTIVE'` | `ACTIVE`, `PAUSED`, `COMPLETED` |
| `goals` | `TEXT` | Nullable | Narrative treatment milestones |
| `created_at` | `TIMESTAMP` | Audit timestamp | Creation timestamp |
| `updated_at` | `TIMESTAMP` | Audit timestamp | Last update timestamp |

---

### 4. `exposure_levels`
**Purpose:** Represents progressive fear-hierarchy steps within a therapy plan, optionally linked to a VR session template and unlock threshold.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Hierarchy step ID |
| `plan_id` | `BIGINT` | `NOT NULL`, **FK** -> `therapy_plans(id)` (`ON DELETE CASCADE`) | Parent therapy plan |
| `session_id` | `BIGINT` | **FK** -> `therapy_sessions(id)` (`ON DELETE SET NULL`) | Optional linked VR template |
| `level_order` | `INT` | `NOT NULL` | Sequential ladder step (1, 2, 3...) |
| `title` | `VARCHAR(150)` | `NOT NULL` | Step name |
| `description` | `TEXT` | Nullable | Exposure scenario description |
| `distress_rating_threshold` | `INT` | `NOT NULL DEFAULT 5` | Target SUDS threshold before unlocking next step |
| `is_unlocked` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Whether patient can enter this tier |
| `notes` | `TEXT` | Nullable | Therapist review notes |
| `created_at` | `TIMESTAMP` | Audit timestamp | Creation timestamp |

---

### 5. `session_assignments`
**Purpose:** Schedules and tracks VR session template assignments given to individual patients, optionally tied to a therapy plan.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Assignment ID |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Assigned patient |
| `session_id` | `BIGINT` | `NOT NULL`, **FK** -> `therapy_sessions(id)` (`ON DELETE CASCADE`) | Assigned VR template |
| `plan_id` | `BIGINT` | **FK** -> `therapy_plans(id)` (`ON DELETE SET NULL`) | Optional parent plan |
| `status` | `VARCHAR(30)` | `NOT NULL DEFAULT 'ASSIGNED'` | `ASSIGNED`, `IN_PROGRESS`, `COMPLETED` |
| `scheduled_date` | `DATE` | Nullable | Scheduled session date |
| `assigned_at` | `TIMESTAMP` | Audit timestamp | Assignment timestamp |

---

### 6. `live_sessions`
**Purpose:** Tracks real-time active VR therapy runs, including live environment state, intensity level, breathing cue status, and therapist messages.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Live session run ID |
| `session_id` | `BIGINT` | `NOT NULL`, **FK** -> `therapy_sessions(id)` (`ON DELETE CASCADE`) | Base session template |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Participating patient |
| `therapist_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Controlling therapist |
| `state` | `VARCHAR(30)` | `NOT NULL DEFAULT 'SCHEDULED'` | `SCHEDULED`, `RUNNING`, `PAUSED`, `COMPLETED`, `EMERGENCY_STOPPED` |
| `current_environment` | `VARCHAR(50)` | `NOT NULL` | Active WebXR scene |
| `current_intensity` | `INT` | `NOT NULL DEFAULT 1` | Live intensity level |
| `breathing_guide_active` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` | Live breathing guide overlay state |
| `elapsed_seconds` | `INT` | `NOT NULL DEFAULT 0` | Active duration elapsed |
| `current_heart_rate` | `INT` | `DEFAULT 75` | Latest streamed BPM |
| `current_stress_score` | `INT` | `DEFAULT 4` | Latest streamed SUDS/stress score |
| `in_vr_message` | `VARCHAR(255)` | Nullable | Live text cue shown in VR HUD |
| `started_at` | `TIMESTAMP` | Nullable | Session start timestamp |
| `ended_at` | `TIMESTAMP` | Nullable | Session end timestamp |
| `created_at` | `TIMESTAMP` | Audit timestamp | Record creation timestamp |

---

### 7. `session_results`
**Purpose:** Records clinical outcomes after a VR therapy run completes or stops, capturing pre/post stress deltas, heart-rate metrics, and emergency flags.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Result record ID |
| `session_id` | `BIGINT` | `NOT NULL`, **FK** -> `therapy_sessions(id)` (`ON DELETE CASCADE`) | Session template executed |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Participating patient |
| `pre_stress_score` | `INT` | `NOT NULL` | Stress rating before session |
| `post_stress_score` | `INT` | `NOT NULL` | Stress rating after session |
| `duration_seconds` | `INT` | `NOT NULL DEFAULT 0` | Actual run duration |
| `average_heart_rate` | `INT` | `DEFAULT 75` | Session mean BPM |
| `peak_heart_rate` | `INT` | `DEFAULT 85` | Session peak BPM |
| `emergency_stopped` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Whether emergency stop triggered |
| `stop_reason` | `VARCHAR(255)` | Nullable | Reason if aborted early |
| `completion_notes` | `TEXT` | Nullable | Clinical summary notes |
| `completed_at` | `TIMESTAMP` | Audit timestamp | Completion time |

**Indexes:** `idx_results_patient(patient_id)`

---

### 8. `feedbacks`
**Purpose:** Captures patient post-session comfort ratings, cybersickness/nausea scores, comments, and adaptive intensity adjustments.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Feedback ID |
| `result_id` | `BIGINT` | **FK** -> `session_results(id)` (`ON DELETE SET NULL`) | Optional linked outcome record |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Submitting patient |
| `session_id` | `BIGINT` | `NOT NULL`, **FK** -> `therapy_sessions(id)` (`ON DELETE CASCADE`) | Rated VR template |
| `rating` | `INT` | `NOT NULL` | Overall helpfulness rating (1–5) |
| `comfort_score` | `INT` | `NOT NULL` | VR immersion comfort score |
| `nausea_score` | `INT` | `NOT NULL` | Cybersickness rating |
| `comments` | `TEXT` | Nullable | Patient narrative feedback |
| `applied_adjustment` | `TEXT` | Nullable | Adaptive strategy adjustment summary |
| `created_at` | `TIMESTAMP` | Audit timestamp | Submission timestamp |

---

### 9. `vr_devices`
**Purpose:** Manages VR headsets, mobile WebXR devices, temporary 6-digit pairing codes, heartbeat status, and admin block flags.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Registered device ID |
| `device_name` | `VARCHAR(100)` | `NOT NULL` | Friendly device label |
| `device_type` | `VARCHAR(30)` | `NOT NULL` | `META_QUEST`, `MOBILE_CARDBOARD`, `DESKTOP_WEBXR` |
| `pairing_code` | `VARCHAR(10)` | Nullable | Short-lived 6-digit pairing PIN |
| `code_expires_at` | `TIMESTAMP` | Nullable | Expiration time for pairing PIN |
| `status` | `VARCHAR(30)` | `NOT NULL DEFAULT 'DISCONNECTED'` | `PAIRED`, `ACTIVE`, `DISCONNECTED`, `BLOCKED` |
| `last_heartbeat` | `TIMESTAMP` | Nullable | Last telemetry/device ping timestamp |
| `patient_id` | `BIGINT` | **FK** -> `users(id)` (`ON DELETE SET NULL`) | Currently paired patient |
| `ip_address` | `VARCHAR(45)` | Nullable | Device network IP |
| `is_blocked` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Admin device block flag |
| `created_at` | `TIMESTAMP` | Audit timestamp | Registration time |

**Indexes:** `idx_devices_code(pairing_code)`

---

### 10. `telemetry_samples`
**Purpose:** Stores time-series biometric samples (heart rate, HRV, stress score, breathing rate) streamed during live VR sessions or device simulations.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Sample ID |
| `live_session_id` | `BIGINT` | **FK** -> `live_sessions(id)` (`ON DELETE CASCADE`) | Associated live VR session |
| `patient_id` | `BIGINT` | Logical ref -> `users(id)` | Patient generating sample |
| `heart_rate` | `INT` | `NOT NULL` | Beats per minute |
| `stress_score` | `INT` | `NOT NULL` | Stress/SUDS reading (1–10) |
| `hrv` | `INT` | `NOT NULL DEFAULT 65` | Heart rate variability (ms) |
| `breathing_rate` | `INT` | `NOT NULL DEFAULT 16` | Breaths per minute |
| `recorded_at` | `TIMESTAMP` | Audit timestamp | Sample capture timestamp |

**Indexes:** `idx_telemetry_live(live_session_id)`

---

### 11. `mood_entries`
**Purpose:** Stores daily patient self-reported mood scores, primary emotions, and reflection notes.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Mood log ID |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Authoring patient |
| `score` | `INT` | `NOT NULL` | Mood score (1–10) |
| `primary_emotion` | `VARCHAR(50)` | `NOT NULL` | Dominant emotion tag |
| `notes` | `TEXT` | Nullable | Journal entry notes |
| `recorded_at` | `TIMESTAMP` | Audit timestamp | Entry timestamp |

---

### 12. `thought_records`
**Purpose:** Implements CBT (Cognitive Behavioral Therapy) ABC/thought-challenging worksheets tracking automatic thoughts and rational reframes.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Thought record ID |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Authoring patient |
| `situation` | `TEXT` | `NOT NULL` | Triggering context |
| `automatic_thought` | `TEXT` | `NOT NULL` | Initial anxious thought |
| `cognitive_distortion` | `VARCHAR(100)` | `NOT NULL` | Identified CBT distortion |
| `rational_response` | `TEXT` | `NOT NULL` | Balanced rational reframe |
| `outcome_belief` | `INT` | `NOT NULL` | Post-reframe distress/belief score |
| `created_at` | `TIMESTAMP` | Audit timestamp | Creation timestamp |

---

### 13. `homework`
**Purpose:** Tracks between-session therapeutic tasks assigned by therapists to patients, along with due dates and reminder status.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Homework item ID |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Assigned patient |
| `therapist_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Assigning therapist |
| `title` | `VARCHAR(150)` | `NOT NULL` | Task summary |
| `description` | `TEXT` | Nullable | Instructions / patient notes |
| `due_date` | `DATE` | `NOT NULL` | Target completion date |
| `completed` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Completion status |
| `reminder_sent` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Background reminder dispatch flag |
| `created_at` | `TIMESTAMP` | Audit timestamp | Assignment creation time |

---

### 14. `badges`
**Purpose:** Stores gamified milestone achievements awarded to patients by the Strategy-based badge evaluator.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Badge award ID |
| `patient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Recipient patient |
| `badge_type` | `VARCHAR(50)` | `NOT NULL` | Milestone key (e.g., `FIRST_SESSION`) |
| `title` | `VARCHAR(100)` | `NOT NULL` | Display badge title |
| `description` | `VARCHAR(255)` | `NOT NULL` | Criteria achieved |
| `icon_name` | `VARCHAR(50)` | `NOT NULL` | UI icon identifier |
| `awarded_at` | `TIMESTAMP` | Audit timestamp | Award timestamp |

---

### 15. `messages`
**Purpose:** Stores asynchronous clinical direct messages exchanged between therapists and patients.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Message ID |
| `sender_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Sender user |
| `recipient_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Recipient user |
| `content` | `TEXT` | `NOT NULL` | Message body |
| `is_read` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` | Read receipt flag |
| `sent_at` | `TIMESTAMP` | Audit timestamp | Send timestamp |

---

### 16. `support_tickets`
**Purpose:** Manages user-submitted technical or clinical support requests tracked by administrators.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Ticket ID |
| `created_by` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Reporting user |
| `title` | `VARCHAR(150)` | `NOT NULL` | Issue subject |
| `description` | `TEXT` | `NOT NULL` | Issue details |
| `priority` | `VARCHAR(20)` | `NOT NULL DEFAULT 'MEDIUM'` | `LOW`, `MEDIUM`, `HIGH` |
| `status` | `VARCHAR(20)` | `NOT NULL DEFAULT 'OPEN'` | `OPEN`, `IN_PROGRESS`, `RESOLVED`, `CLOSED` |
| `created_at` | `TIMESTAMP` | Audit timestamp | Creation timestamp |
| `updated_at` | `TIMESTAMP` | Audit timestamp | Last update timestamp |

---

### 17. `ticket_replies`
**Purpose:** Stores threaded follow-up replies posted on a support ticket by the requester or administrators.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Reply ID |
| `ticket_id` | `BIGINT` | `NOT NULL`, **FK** -> `support_tickets(id)` (`ON DELETE CASCADE`) | Parent ticket |
| `author_id` | `BIGINT` | `NOT NULL`, **FK** -> `users(id)` (`ON DELETE CASCADE`) | Reply author |
| `message` | `TEXT` | `NOT NULL` | Reply text |
| `created_at` | `TIMESTAMP` | Audit timestamp | Reply timestamp |

---

### 18. `system_settings`
**Purpose:** Persists runtime administrative configuration key-value pairs such as telemetry intervals, default intensity limits, and system banners.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Setting row ID |
| `setting_key` | `VARCHAR(100)` | `NOT NULL`, **UK** | Configuration key name |
| `setting_value` | `VARCHAR(255)` | `NOT NULL` | Configuration value |
| `description` | `VARCHAR(255)` | Nullable | Human-readable explanation |
| `updated_at` | `TIMESTAMP` | Audit timestamp | Last modification time |

---

### 19. `audit_logs`
**Purpose:** Records security and administrative actions with user attribution, detail payloads, and client IP addresses for traceability.

| Column | Data Type | Constraints / Keys | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | **PK**, `AUTO_INCREMENT` | Audit log ID |
| `user_id` | `BIGINT` | **FK** -> `users(id)` (`ON DELETE SET NULL`) | Acting user (preserved if deleted) |
| `action` | `VARCHAR(100)` | `NOT NULL` | Action code (e.g., `LOGIN_SUCCESS`, `DEVICE_PAIRED`) |
| `details` | `TEXT` | Nullable | Structured details of the event |
| `ip_address` | `VARCHAR(45)` | Nullable | Client IPv4/IPv6 address |
| `created_at` | `TIMESTAMP` | Audit timestamp | Event occurrence time |

---

## 3. Relationships Summary

### One-to-Many (`1:N`) Relationships
- **Therapist -> Session Templates (`users` 1 : 0..N `therapy_sessions`)**: A therapist creates many reusable VR session templates via `created_by` (`ON DELETE SET NULL` preserves clinical templates even if an account is removed).
- **Therapy Plan -> Exposure Hierarchy (`therapy_plans` 1 : N `exposure_levels`)**: Each structured treatment plan decomposes into ordered exposure ladder tiers (`plan_id`, `ON DELETE CASCADE`).
- **Session Template -> Exposure Levels (`therapy_sessions` 1 : 0..N `exposure_levels`)**: A VR scene preset can back multiple hierarchy tiers (`session_id`, `ON DELETE SET NULL`).
- **Live Session -> Biometric Stream (`live_sessions` 1 : 0..N `telemetry_samples`)**: Each live VR run collects time-series biometric samples (`live_session_id`, `ON DELETE CASCADE`).
- **Session Result -> Feedback (`session_results` 1 : 0..N `feedbacks`)**: Outcome summaries can be linked to patient post-session feedback entries (`result_id`, `ON DELETE SET NULL`).
- **Patient -> CBT & Engagement Records (`users` 1 : N `mood_entries`, `thought_records`, `badges`, `session_results`)**: Patient longitudinal self-reports, outcomes, and awards belong exclusively to one patient user (`patient_id`).
- **Patient -> VR Headsets (`users` 1 : 0..N `vr_devices`)**: One patient may pair one or more headsets (`patient_id`, `ON DELETE SET NULL`).
- **Support Ticket -> Replies (`support_tickets` 1 : N `ticket_replies`)**: Each support ticket aggregates chronological conversation replies (`ticket_id`, `ON DELETE CASCADE`).
- **User -> Support Tickets & Audit Logs (`users` 1 : N `support_tickets`, `ticket_replies`, `audit_logs`)**: Tracks ownership of support threads (`ON DELETE CASCADE`) and preserved compliance logs (`ON DELETE SET NULL`).
- **Self-Referencing Supervision (`users` 1 : 0..N `users`)**: Patient profiles logically reference a supervising clinician via `assigned_therapist_id`.

### Many-to-Many (`M:N`) Relationships (via Associative / Junction Tables)
- **Patients <-> VR Session Templates via `session_assignments`**: Many patients can be assigned to many VR session templates across multiple scheduled dates, optionally linked to a `therapy_plans` row (`plan_id`) and tracked with assignment `status`.
- **Therapists <-> Patients via `therapy_plans`**: Many therapists can supervise many patients over time; `therapy_plans` serves as the clinical relationship entity holding condition, duration, and active goals.
- **Patients <-> Therapists <-> Templates via `live_sessions`**: Joins patient, controlling therapist, and VR template into a stateful runtime session instance (`state`, `current_environment`, `current_intensity`).
- **Therapists <-> Patients via `homework`**: Joins assigning therapist (`therapist_id`) and patient (`patient_id`) with due dates, completion flags, and automated reminders.
- **Users <-> Users via `messages`**: Self-referencing associative table linking `sender_id` and `recipient_id` (`users`) for two-way clinical messaging.
- **Patients <-> Session Templates via `feedbacks`**: Connects patients (`patient_id`) and templates (`session_id`) across multiple rated runs.

### Standalone Configuration Table
- **`system_settings`**: Application-wide key/value configuration store read by admin tools, telemetry services, and session defaults.

---

## 4. Visual Diagrams & Print Views

- [PlantUML Source (`er-diagram.puml`)](er-diagram.puml)
- [Interactive Mermaid ER Diagram (`er-diagram.html`)](er-diagram.html) — Open directly in Chrome/Edge to view or screenshot the full 19-table diagram.
- [Table Schema Cards (`database-tables.html`)](database-tables.html) — Styled card view of all 19 tables for presentations and screenshots.
