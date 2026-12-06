# Virtual Reality Therapy Sessions — Connected VR Mental Health Platform

A full-stack Java Web application (**Jakarta Servlets 6.0 / JSP 3.1 / JSTL 3.0 + Raw JDBC + MySQL 8**) for designing, delivering, monitoring, and evaluating **Virtual Reality Exposure Therapy (VRET)** and **Cognitive Behavioral Therapy (CBT)** workflows across **Therapists**, **Patients**, and **Administrators**.

---

## Quick Start for Judges & Evaluators (Zero Setup)

**Requirements:** **Java 17+** (Maven wrapper `mvnw` / `mvnw.cmd` is included; **MySQL installation is optional** for evaluation).

1. **Clone the repository:**
   ```bash
   git clone https://github.com/arshad-mohammad98/VR-Therapy-Session.git
   cd VR-Therapy-Session
   ```
2. **Launch the application with one command:**
   - **Windows (PowerShell / CMD):**
     ```powershell
     .\mvnw.cmd exec:java
     ```
   - **macOS / Linux:**
     ```bash
     ./mvnw exec:java
     ```
   > **Automatic MySQL -> H2 Fallback:** `db.properties` defaults to `db.mode=mysql` with `db.autoFallback=true`. If local MySQL credentials are still placeholders or MySQL is offline, `ConnectionManager` automatically activates the embedded H2 database (`./data/vrtherapy_jdbc_db`) and bootstraps `schema.sql` + `seed.sql` on first start—no manual database configuration needed to evaluate the running application.
   > When starting without a local SSL keystore (`vrtherapy.p12`), HTTP sensor routes stay smoothly accessible on `http://localhost:8080`.
3. **Open in your browser:**
   - **App URL:** http://localhost:8080/login
   - **Interactive Simulator:** http://localhost:8080/simulator
   - **Database Diagrams (open locally in Chrome/Edge):** [`docs/er-diagram.html`](docs/er-diagram.html) and [`docs/database-tables.html`](docs/database-tables.html)
4. **Sign in to evaluate all 3 roles:**
   - **Admin:** `admin` / `admin123` *(check `/admin/status` for live JDBC Health Check)*
   - **Therapist:** `therapist1` / `therapist123`
   - **Patient:** `patient1` / `patient123`
5. **Run all unit & integration tests:**
   ```powershell
   .\mvnw.cmd test
   ```

---

## 1. Overview & Problem Statement

Anxiety disorders, phobias (e.g., acrophobia, social anxiety, claustrophobia, PTSD triggers), and panic conditions respond strongly to structured exposure therapy, yet traditional clinical sessions face three key limitations:
- **Real-world exposure is difficult to stage safely and repeatedly** in a standard clinic room.
- **Clinicians lack real-time physiological feedback** (heart rate, HRV, breathing rate, subjective distress) and dynamic scene control during exposure exercises.
- **Between-session continuity is fragmented** across paper mood logs, worksheets, and static homework instructions.

**Virtual Reality Therapy Sessions** bridges this gap by pairing a Tomcat/Servlet clinical web platform with browser-based **A-Frame 1.5.0 / WebXR VR environments** runnable on a desktop browser, smartphone (Cardboard/mobile VR), or standalone headset (**Meta Quest**), while providing therapists a live control room to adjust exposure intensity, send in-VR grounding prompts, monitor telemetry, and trigger an immediate safety stop.

---

## 2. Features by Role

### Therapist (`/therapist/*`)
- **Therapist Dashboard**: Patient roster overview, recent outcomes, pre/post stress improvement charts, active sessions, and pending homework tracking.
- **VR Session Designer (`/therapist/session-design`)**: Create and customize reusable VR therapy session templates specifying condition type (`ANXIETY`, `PTSD`, `PHOBIA`, `DEPRESSION`, `STRESS`, `INSOMNIA`), WebXR scene (`CALM_BEACH`, `FOREST_WALK`, `HEIGHTS_EXPOSURE`, `SOCIAL_GATHERING`, `BREATHING_ROOM`, `NIGHT_SKY`), duration, intensity level (1–5), audio, and guided breathing defaults.
- **Treatment Plans & Exposure Hierarchy (`/therapist/plan`, `/therapist/hierarchy`)**: Build multi-week therapy plans and ordered graded-exposure ladders with SUDS distress unlock thresholds.
- **Live VR Control Room (`/therapist/live-control`)**: Launch and control patient VR runs in real time—start, pause, resume, adjust intensity, toggle guided breathing cues, switch environments, send in-VR HUD messages, monitor simulated/live biometrics (`/api/telemetry`), and issue an emergency stop.
- **Progress, Feedback & Homework (`/therapist/progress`, `/therapist/feedback`, `/therapist/homework`)**: Review longitudinal clinical outcomes, adaptive intensity adjustments from patient feedback, and assign CBT homework tasks.

### Patient (`/patient/*`)
- **Patient Dashboard**: Overview of assigned VR sessions, therapy plan milestones, mood trend summary, unread therapist messages, and Strategy-awarded achievement badges.
- **VR Device Pairing (`/patient/device-pairing`)**: Register headsets or phones and pair them securely using a 6-digit timed PIN (`/api/device/pair`, `/api/device/ping`).
- **Immersive VR Session Launcher (`/vr/launch`)**: Launch interactive WebXR / Three.js therapy scenes synced via `/api/commands` polling with live therapist cues, guided breathing overlay, comfort controls, and a one-tap **Emergency Stop & Grounding** flow (`/api/emergency-stop`, `/patient/emergency-grounding`).
- **Mood Journal & CBT Thought Records (`/patient/mood-journal`, `/patient/thought-record`)**: Track daily mood scores, emotions, automatic anxious thoughts, cognitive distortions, and rational reframes.
- **Homework, Feedback & Direct Messaging (`/patient/homework`, `/feedback`, `/messages`)**: Complete assigned tasks, submit post-session comfort/cybersickness feedback (triggering adaptive intensity adjustments), and message the assigned therapist.

### Admin (`/admin/*`)
- **Admin Dashboard & System Status (`/dashboard`, `/admin/status`)**: Platform KPIs, HTTP request metrics, memory telemetry, security/audit event log, and **live JDBC Connection Pool Health Check** (`/admin/db-health`).
- **User & Role Management (`/admin/users`)**: Search, create, activate/deactivate, and review Therapist, Patient, and Admin accounts.
- **VR Device Governance (`/admin/devices`)**: Monitor connected VR headsets/browsers, revoke or block suspicious/lost devices, and view device heartbeats.
- **System Settings & Support Tickets (`/admin/settings`, `/tickets`)**: Configure runtime telemetry intervals, default VR limits, and respond to/resolve user support tickets.

### Interactive Simulator (`/simulator`)
- Built-in **Telemetry & Device Simulator** for demonstrating VR pairing, live heart-rate/stress telemetry injection, and crisis-trigger response without requiring physical biometric wearables.

---

## 3. VR Connection & Live Session Summary

1. **Pairing**: The therapist or patient registers a device (`vr_devices`) and generates a time-limited 6-digit pairing PIN, or launches `/vr/launch` directly after logging in.
2. **VR Scene Rendering**: Interactive WebXR scenes rendered via **A-Frame 1.5.0 (Three.js)** (`src/main/webapp/WEB-INF/views/vr/launch.jsp` and `src/main/webapp/static/vr/environments.js`) run responsively on desktop, mobile orientation viewers, and Meta Quest browsers.
3. **Real-Time Control Loop**:
   - The **Therapist Live Control Room** sends live updates via `/api/commands` (scene switch, intensity adjustment `1..5`, breathing guide toggle, in-VR encouragement message, pause/resume/complete, or emergency stop).
   - The **VR View** polls `/api/commands` for state updates and streams biometric samples (heart rate, stress score, HRV, breathing rate) to `/api/telemetry` via the Observer/Telemetry pipeline.
4. **Safety First**: An **Emergency Stop** button immediately halts exposure intensity, logs a high-priority clinical alert, preserves the `session_results` record, and guides the patient to the grounding view (`/patient/emergency-grounding`).

---

## 4. Tech Stack & Requirements

| Layer | Technology |
| :--- | :--- |
| **Language & Runtime** | Java 17 (LTS) |
| **Web Layer** | Jakarta Servlet 6.0, JSP 3.1, JSTL 3.0 |
| **Server / Packaging** | Apache Tomcat 10.1 (external WAR deploy or embedded `tomcat-embed-core` `10.1.20`) |
| **Build Tool** | Apache Maven 3.9+ (wrapper `mvnw` / `mvnw.cmd` included) |
| **Database** | MySQL 8.x (primary default) with H2 2.2+ MySQL-mode optional embedded fallback |
| **Persistence** | Pure JDBC (`ConnectionManager` pool + `PreparedStatement` + `try-with-resources`) |
| **Security** | jBCrypt (`0.4`) password hashing, HTTPS redirect filter (`HttpsRedirectFilter`), role-based session guards |
| **Frontend & 3D VR** | Vanilla HTML5/CSS3 (CSS custom properties, responsive grid), ES6 JS, A-Frame 1.5.0 (WebXR / Three.js) |
| **JSON & Logging** | Gson `2.10.1`, SLF4J `2.0.12` |
| **Testing** | JUnit 5 (`5.10.2`) & Mockito (`5.11.0`) |

---

## 5. Step-by-Step Setup

### Option A: Default Setup with MySQL 8 & MySQL Workbench / CLI

1. **Create the `vrtherapy_db` schema and tables using `schema.sql`** (includes `CREATE DATABASE IF NOT EXISTS vrtherapy_db` and `USE vrtherapy_db;`):
   - **In MySQL Workbench**: Open `schema.sql` (`File` -> `Open SQL Script...`), select the entire script (`Ctrl+A`), and click **Execute** (lightning bolt icon). Refresh the **Schemas** pane to confirm `vrtherapy_db` and all 19 tables are created.
   - **Via MySQL CLI**:
     ```bash
     mysql -u your_username -p < schema.sql
     ```
2. **Load sample seed data using `seed.sql`** (includes `USE vrtherapy_db;`):
   - **In MySQL Workbench**: Open `seed.sql` (`File` -> `Open SQL Script...`), press `Ctrl+Shift+Enter` (Execute All), and verify sample users/sessions appear under `vrtherapy_db`.
   - **Via MySQL CLI**:
     ```bash
     mysql -u your_username -p < seed.sql
     ```
3. **Configure `db.properties`** (edit both root `db.properties` and `src/main/resources/db.properties` before building the WAR, or pass `-Dvr.db.user=... -Dvr.db.password=...`; `db.mode=mysql` and `db.autoFallback=true` are set by default):
   ```properties
   db.mode=mysql
   db.autoFallback=true
   db.mysql.url=jdbc:mysql://localhost:3306/vrtherapy_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8
   db.mysql.user=your_username
   db.mysql.password=your_password
   pool.initialSize=5
   pool.maxSize=20
   pool.connectionTimeoutMs=5000
   ```
   > **Automatic & Manual H2 Fallback:** With `db.autoFallback=true`, if MySQL credentials remain placeholders or MySQL is offline, the app falls back to the embedded H2 database (`./data/vrtherapy_jdbc_db`) and bootstraps `schema.sql` + `seed.sql` automatically. Set `db.autoFallback=false` (or `-Dvr.db.autoFallback=false`) for strict MySQL-only mode, or pass `-Dvr.db.mode=embedded` to select H2 directly. `mvn test` uses H2 automatically via Surefire.
4. **Build the WAR package**:
   ```bash
   mvn clean package
   # Or using the Maven wrapper on Windows:
   .\mvnw.cmd clean package
   ```
   This produces `target/vr-therapy-sessions.war`.
5. **Deploy on Apache Tomcat 10.1**:
   - Copy `target/vr-therapy-sessions.war` into `<TOMCAT_HOME>/webapps/` (or rename it `ROOT.war` if deploying at `/`).
   - Start Tomcat (`bin/startup.bat` or `bin/startup.sh`).
6. **Open the application**:
   - External WAR deploy: `http://localhost:8080/vr-therapy-sessions/login`
   - Embedded Tomcat (`mvn exec:java` / `.\mvnw.cmd exec:java`): `http://localhost:8080/login`

---

## 6. Enabling HTTPS on Port 8443 (Phone & Meta Quest VR)

Mobile WebXR, **DeviceOrientation**, and **Meta Quest** VR sessions require a secure origin (`HTTPS`) when accessed over a local Wi-Fi LAN IP.

1. **Generate a local self-signed PKCS12 keystore** with your machine's LAN IP Subject Alternative Name (SAN):
   - Windows:
     ```bat
     scripts\generate-cert.bat
     ```
   - macOS / Linux:
     ```bash
     ./scripts/generate-cert.sh
     ```
   - This creates `vrtherapy.p12` (ignored by Git via `*.p12`). For embedded Tomcat (`MainServer`), `app.properties` reads `server.https.port=8443` and `server.keystore.file=vrtherapy.p12`; provide the keystore password via `-Dvr.keystore.password=...` or `VR_KEYSTORE_PASSWORD=...`.
2. **External Tomcat 10.1 (`conf/server.xml`)**:
   ```xml
   <Connector port="8443" protocol="org.apache.coyote.http11.Http11NioProtocol"
              maxThreads="150" SSLEnabled="true">
       <SSLHostConfig>
           <Certificate certificateKeystoreFile="conf/vrtherapy.p12"
                        certificateKeystorePassword="your_keystore_password"
                        certificateKeystoreType="PKCS12" />
       </SSLHostConfig>
   </Connector>
   ```
3. **Allow Windows Firewall inbound traffic** on ports `8080` and `8443` for Private Wi-Fi, then open `https://<YOUR-PC-LAN-IP>:8443/login` on your smartphone or Meta Quest browser and proceed past the self-signed certificate warning. (See [`docs/https-setup.md`](docs/https-setup.md) for full details.)

---

## 7. Default Login Accounts (`seed.sql`)

All seeded accounts use verified BCrypt password hashes (`$2a$10$...`):

| Role | Username(s) | Password | Capabilities |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin` | `admin123` | User/device management, system settings, DB health check, audit logs, support tickets |
| **Therapist** | `therapist1`, `therapist2` | `therapist123` | Session designer, treatment plans, exposure hierarchy, live control room, progress & homework |
| **Patient** | `patient1`, `patient2`, `patient3`, `patient4`, `patient5` | `patient123` | Device pairing, WebXR session launcher, mood journal, CBT thought records, homework, feedback |

---

## 8. Project Folder Structure

```text
Java Project/
├── db.properties                         # Active JDBC database & pool configuration (placeholders committed)
├── db.properties.example                 # Template configuration for MySQL 8 and embedded H2 modes
├── LICENSE                               # MIT Open Source License
├── pom.xml                               # Maven build descriptor (Java 17, Servlet 6, JUnit 5, WAR)
├── schema.sql                            # MySQL 8 / H2 DDL for all 19 tables and 5 indexes
├── seed.sql                              # Initial admin, therapist, patient, session, and demo data
├── docs/                                 # Architecture, UML, ER diagrams, schema cards, and Review 2 docs
│   └── screenshots/                      # Screenshot assets directory and capture checklist
├── scripts/                              # Self-signed PKCS12 HTTPS certificate generators (.bat / .sh)
└── src/
    ├── main/
    │   ├── java/com/vrtherapy/
    │   │   ├── MainServer.java           # Embedded Tomcat 10.1 bootstrap entry point (HTTP 8080 + HTTPS 8443)
    │   │   ├── dao/                      # Pure JDBC Data Access Object interfaces for domain persistence
    │   │   ├── dao/impl/                 # MySQL/H2 PreparedStatement JDBC implementations using ConnectionManager
    │   │   ├── dto/                      # Data Transfer Objects for API payloads, telemetry metrics, and dashboard summaries
    │   │   ├── exception/                # Custom domain and JDBC runtime exceptions (DatabaseException, ValidationException, etc.)
    │   │   ├── factory/                  # Factory Method classes instantiating WebXR environment descriptors (VrEnvironmentFactory)
    │   │   ├── filter/                   # Servlet filters for RBAC authentication guards, HTTPS redirect, and request timing
    │   │   ├── listener/                 # ServletContext and HttpSession lifecycle listeners bootstrapping DB & background workers
    │   │   ├── model/                    # Domain POJO entities mirroring the 19 relational database tables
    │   │   ├── observer/                 # Observer pattern components reacting to live biometric crisis/stress spikes
    │   │   ├── service/                  # Business service interfaces decoupling servlets from persistence rules
    │   │   ├── service/impl/             # Transactional business logic, BCrypt validation, adaptive adjustments, and telemetry services
    │   │   ├── servlet/                  # Jakarta Servlet controllers handling page routing, form POSTs, and REST/AJAX endpoints
    │   │   ├── strategy/                 # Strategy pattern calculators for badge awards and post-feedback intensity adaptation
    │   │   ├── thread/                   # Daemon background workers monitoring device heartbeats, reminders, and stale sessions
    │   │   ├── util/                     # ConnectionManager JDBC pool, DbHealthCheck, password/validation/CSV utilities
    │   │   └── vrenvironment/            # Concrete VR scene descriptors (Beach, Forest, Heights, Social, BreathingRoom, NightSky)
    │   ├── resources/
    │   │   ├── app.properties            # Server HTTP/HTTPS ports, keystore path, and redirect toggles
    │   │   ├── db.properties             # Classpath database configuration mirror
    │   │   ├── schema.sql                # Classpath DDL schema for automatic bootstrap
    │   │   └── seed.sql                  # Classpath seed data for automatic demo initialization
    │   └── webapp/
    │       ├── WEB-INF/web.xml           # Deployment descriptor, listeners, filters, and error mappings
    │       ├── WEB-INF/views/            # Responsive JSP templates organized by role (admin, therapist, patient, vr, shared, layout)
    │       └── static/                   # Shared theme stylesheet (style.css), client helpers (app.js), and A-Frame/WebXR scenes
    └── test/java/com/vrtherapy/          # JUnit 5 & Mockito test suites (models, services, strategies, filters, JDBC health check)
```

---

## 9. Database Design Summary (19 Tables)

Full column definitions, foreign keys, indexes, and ER diagrams are documented in:
- [`docs/database-design.md`](docs/database-design.md)
- [`docs/er-diagram.html`](docs/er-diagram.html) *(open in browser to view interactive Mermaid ER diagram)*
- [`docs/database-tables.html`](docs/database-tables.html) *(styled table schema cards)*
- [`docs/er-diagram.puml`](docs/er-diagram.puml)

| # | Table | Purpose |
| :--- | :--- | :--- |
| 1 | `users` | Accounts (Admin, Therapist, Patient), BCrypt credentials, and clinical profile fields |
| 2 | `therapy_sessions` | Reusable VR exposure session templates, environments, durations, and defaults |
| 3 | `therapy_plans` | Multi-week structured treatment plans connecting patients and therapists |
| 4 | `exposure_levels` | Graded fear-hierarchy ladder tiers tied to therapy plans and optional VR presets |
| 5 | `session_assignments` | Patient-to-template schedule assignments linking plans, dates, and statuses |
| 6 | `live_sessions` | Real-time VR session execution state, active scene, intensity, and HUD messages |
| 7 | `session_results` | Completed session clinical outcomes (pre/post stress delta, HR metrics, stop flags) |
| 8 | `feedbacks` | Patient comfort, cybersickness ratings, comments, and adaptive intensity outcomes |
| 9 | `vr_devices` | Registered VR headsets/browsers, timed 6-digit pairing PINs, and block states |
| 10 | `telemetry_samples` | Time-series biometric streams (heart rate, stress score, HRV, breathing rate) |
| 11 | `mood_entries` | Patient daily mood scores, emotion tags, and journal reflections |
| 12 | `thought_records` | CBT worksheets recording anxious thoughts, cognitive distortions, and reframes |
| 13 | `homework` | Between-session therapeutic tasks assigned by therapists with due dates and reminders |
| 14 | `badges` | Gamified milestone achievements awarded automatically by badge strategies |
| 15 | `messages` | Asynchronous therapist-patient direct messages with unread tracking |
| 16 | `support_tickets` | User-submitted technical or clinical support requests managed by admins |
| 17 | `ticket_replies` | Threaded discussion replies on support tickets |
| 18 | `system_settings` | Global administrative configuration key-value pairs |
| 19 | `audit_logs` | Traceable log of login, pairing, administrative, and safety events |

---

## 10. Screenshots (`/docs/screenshots/`)

Captured application screenshots stored under `docs/screenshots/` (checklist in [`docs/screenshots/README.md`](docs/screenshots/README.md)):

| Screen | Screenshot Preview |
| :--- | :--- |
| Login Page | ![Login Screen](docs/screenshots/Login.png) |
| Therapist Dashboard | ![Therapist Dashboard](docs/screenshots/Therapist%20Dashboard.png) |
| Live VR Control Room | ![Live Control Room](docs/screenshots/Live%20Room.png) |
| Immersive VR Session | ![VR Session](docs/screenshots/VR.png) |
| Patient Dashboard | ![Patient Dashboard](docs/screenshots/Patient%20Dashboard.png) |
| Admin Dashboard | ![Admin Dashboard](docs/screenshots/Admin%20Dashboard.png) |
| Admin Status & JDBC Health | ![Admin JDBC Health](docs/screenshots/Admin%20JDBC.png) |
| Database ER Diagram | ![ER Diagram](docs/screenshots/ER%20Diagram.png) |

*(Optional additional captures tracked in [`docs/screenshots/README.md`](docs/screenshots/README.md): VR Session Designer and Patient Device Pairing.)*

---

## 11. Team Members

| Name | Admission Number | Primary Contributions |
| :--- | :--- | :--- |
| Mohammad Arshad | `[Admission Number]` | Architecture, JDBC Layer, Servlets, VR Control Room & Review 2 Integration |
| Aadarsh Narayan Mishra | `[Admission Number]` | `[Module / Role]` |
| Meenakshi Kapkoti | `[Admission Number]` | `[Module / Role]` |

*(Update placeholder names and admission numbers before final academic submission.)*

---

## 12. Academic Disclaimer

> **Disclaimer:** This software is an **academic prototype** built for educational and demonstration purposes (Java Web / Servlet / JSP / JDBC Review 2). Simulated biometric values and virtual reality exposure templates are **not** certified medical devices and must not be used for real-world clinical diagnosis, emergency intervention, or unsupervised psychological treatment.

Licensed under the [MIT License](LICENSE).
