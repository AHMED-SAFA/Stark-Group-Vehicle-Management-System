<div align="center">

# Stark Group Vehicle Management System (VMS)

**A full-stack fleet management platform built with Flutter Web and Spring Boot.**

Assignment 2 for the Datavvy Academy course *Build a Full-Stack Web App with Flutter & Spring Boot* — extending the core VMS into a production-style fleet management system.

</div>

## Overview

The Stark Group Vehicle Management System (VMS) provides an authenticated, responsive web portal for managing an enterprise vehicle fleet. Built with **Clean Architecture** on both Flutter Web (`flutter_bloc` / Cubit, Dio) and Spring Boot 3.2.5 (REST API, JWT Security, Spring Data JPA, PostgreSQL), Assignment 2 adds **10 advanced fleet management capabilities**:

1. **Vehicle Document Upload** — Upload and download Registration, Tax Token, Insurance, Fitness Certificate, Route Permit, Pollution Certificate, and other compliance documents (`multipart/form-data`).
2. **Document Expiry Tracking** — Store issue/expiry dates and compute `VALID`, `EXPIRING_SOON`, `EXPIRED`, and `NO_EXPIRY` indicators with remaining/overdue day counts.
3. **Vehicle Maintenance Management** — Record service date, maintenance type, cost, workshop/vendor, odometer reading, and notes.
4. **Maintenance History** — View chronological per-vehicle maintenance logs and total service spend.
5. **Vehicle Status Management** — Full support for `ACTIVE`, `INACTIVE`, and `MAINTENANCE` states via forms and quick status chips (`PATCH /api/vehicles/{id}/status`).
6. **Vehicle Search** — Server-side search across vehicle number (primary), brand, model, owner name, color, and assigned driver.
7. **Server-Side Filtering, Sorting & Pagination** — JPA `Specification` + `Pageable` filtering by status, type, driver, and search query, with sortable columns and selectable page sizes (`10`, `20`, `30`, `50`).
8. **Driver Management** — Full Driver CRUD with license number uniqueness, license expiry tracking, contact info, and driver status (`ACTIVE`, `ON_LEAVE`, `INACTIVE`).
9. **Driver–Vehicle Assignment** — Assign or reassign a driver to any vehicle via the vehicle form or quick assignment (`PATCH /api/vehicles/{id}/assign-driver`).
10. **Dashboard & Summary** — Real-time KPI cards, interactive charts (Fleet Status Donut Chart, Document Compliance Bar, Maintenance Spend Breakdown), document expiry alerts, recent maintenance logs, and a Driver Directory with detail modals.

---

## Technology stack

| Area | Technologies |
|---|---|
| Frontend | Flutter Web, Dart, `flutter_bloc` / Cubit, Dio, `file_picker`, `intl` |
| Frontend architecture | Clean Architecture (Presentation / Domain / Data) |
| Backend | Java 21, Spring Boot 3.2.5, Spring Security, Spring Data JPA |
| API and authentication | REST / JSON, Multipart File Upload, JWT (`jjwt`) |
| Database | PostgreSQL (Neon in production, H2 PostgreSQL-mode for tests) |
| ORM | Hibernate |
| Build tools | Maven 3.9.x, Flutter SDK |
| Frontend hosting | Netlify |
| Backend hosting | Render Web Service (Docker) |
| Local container workflow | Docker, Docker Compose |

---

## Architecture

### Deployment architecture

```mermaid
flowchart LR
    Browser[User Browser]
    Netlify[Netlify<br/>Flutter Web]
    Render[Render<br/>Spring Boot REST API]
    Neon[(Neon<br/>PostgreSQL)]
    Storage[(Local / Volume<br/>Document Storage)]

    Browser -->|HTTPS| Netlify
    Netlify -->|JSON + Multipart + JWT| Render
    Render -->|JDBC over TLS| Neon
    Render -->|Read / Write Files| Storage
```

### Full-stack clean architecture

```mermaid
flowchart TB
    subgraph Frontend[Flutter Web - Clean Architecture]
        UI[Dashboard, Vehicles, Drivers, Detail Dialogs] --> Cubits[Cubits: Auth, Dashboard, Vehicle, Detail, Driver]
        Cubits --> Domain[Domain Entities & Repository Interfaces]
        Domain --> Data[Repository Implementations]
        Data --> Remote[Dio Remote Data Sources]
    end
    Remote -->|REST API + Bearer JWT| API[Spring Boot Controllers]
    API --> Service[Service Layer & FileStorageService]
    Service --> Repo[Spring Data JPA & Specifications]
    Repo --> DB[(PostgreSQL)]
    Service --> Disk[(Upload Directory)]
```

### Database entity-relationship diagram

```mermaid
erDiagram
    DRIVERS ||--o{ VEHICLES : "assigned to"
    VEHICLES ||--o{ VEHICLE_DOCUMENTS : "has"
    VEHICLES ||--o{ MAINTENANCE_RECORDS : "logs"

    DRIVERS {
        bigint id PK
        varchar full_name
        varchar license_number UK
        varchar phone
        varchar email
        date license_expiry_date
        varchar address
        varchar status
        timestamp created_at
        timestamp updated_at
    }

    VEHICLES {
        bigint id PK
        varchar vehicle_number UK
        varchar brand
        varchar model
        varchar type
        varchar color
        int year
        varchar owner_name
        varchar status
        date registration_date
        bigint driver_id FK
        timestamp created_at
        timestamp updated_at
    }

    VEHICLE_DOCUMENTS {
        bigint id PK
        bigint vehicle_id FK
        varchar document_type
        varchar document_number
        varchar title
        date issue_date
        date expiry_date
        varchar file_name
        varchar stored_file_name
        varchar content_type
        bigint file_size
        varchar notes
        timestamp created_at
        timestamp updated_at
    }

    MAINTENANCE_RECORDS {
        bigint id PK
        bigint vehicle_id FK
        date maintenance_date
        varchar maintenance_type
        decimal cost
        varchar workshop_vendor
        int odometer_reading
        varchar notes
        timestamp created_at
        timestamp updated_at
    }
```

### Document upload & expiry tracking flow

```mermaid
sequenceDiagram
    actor Admin
    participant UI as Flutter VehicleDetailDialog
    participant API as VehicleDocumentController
    participant Storage as LocalFileStorageService
    participant DB as PostgreSQL

    Admin->>UI: Select file, type & expiry date
    UI->>API: POST /api/vehicles/{id}/documents (multipart/form-data + JWT)
    API->>Storage: storeFile(file) with UUID filename
    Storage-->>API: storedFileName
    API->>DB: INSERT into vehicle_documents
    DB-->>API: Saved VehicleDocument
    API-->>UI: 201 Created + expiryStatus (VALID / EXPIRING_SOON / EXPIRED)
    UI-->>Admin: Refresh Documents tab & compliance badge
```

---

## Screenshots

> Add your screenshots in the sections below after capturing them.

### Dashboard & Analytics Charts

<!-- Add Dashboard & Charts screenshot here -->

### Driver Details & Directory on Dashboard

<!-- Add Dashboard Driver Details screenshot here -->

### Vehicles List (Search, Filters, Sorting & Server-Side Pagination)

<!-- Add Vehicles Table & Filters screenshot here -->

### Vehicle Details — Overview, Quick Status & Driver Assignment

<!-- Add Vehicle Details Overview screenshot here -->

### Vehicle Details — Compliance Documents & Expiry Tracking

<!-- Add Vehicle Documents & Upload screenshot here -->

### Vehicle Details — Maintenance History & Service Log

<!-- Add Maintenance History screenshot here -->

### Driver Management (CRUD)

<!-- Add Driver Management screenshot here -->

### Responsive Mobile View & Dark Mode

<!-- Add Mobile View & Dark Mode screenshots here -->

---

## Repository layout

```text
assignment2/
├── .env-example
├── Dockerfile
├── compose.yaml
├── run.sh
├── docs/adr/                                 # Architecture decision records
├── vms-backend/
│   ├── pom.xml
│   └── src/
│       ├── main/java/com/starkgroup/vms/
│       │   ├── config/                       # Security, CORS, Web configuration
│       │   ├── controller/                   # Auth, Dashboard, Vehicle, Document, Maintenance, Driver
│       │   ├── dto/                          # Request & Response DTOs + PageResponse<T>
│       │   ├── entity/                       # Vehicle, Driver, VehicleDocument, MaintenanceRecord
│       │   ├── enums/                        # VehicleStatus, VehicleType, DriverStatus, DocumentType, etc.
│       │   ├── exception/                    # GlobalExceptionHandler & custom exceptions
│       │   ├── mapper/                       # Entity <-> DTO mappers
│       │   ├── repository/                   # JPA repositories & Specifications
│       │   ├── security/                     # JWT authentication filter & provider
│       │   └── service/                      # Business logic & LocalFileStorageService
│       ├── main/resources/
│       │   ├── application.properties
│       │   └── data.sql                      # Idempotent schema constraint & sample data seed
│       └── test/
│           ├── java/com/starkgroup/vms/      # Unit & MockMvc integration tests
│           └── resources/application.properties # In-memory H2 test profile
└── vms-frontend/
    ├── web/_redirects                        # Netlify Flutter route fallback
    ├── pubspec.yaml
    ├── lib/
    │   ├── core/                             # Constants, network (Dio), theme, validators, file downloader
    │   ├── data/                             # Remote data sources, models, repository impls
    │   ├── domain/                           # Entities & repository interfaces
    │   └── presentation/
    │       ├── app/                          # VmsApp & AuthGate
    │       ├── auth/                         # LoginPage
    │       ├── blocs/                        # AuthCubit, DashboardCubit, VehicleCubit, VehicleDetailCubit, DriverCubit
    │       ├── dashboard/                    # DashboardPage (KPIs, alerts, maintenance, drivers)
    │       ├── drivers/                      # DriverPage & DriverFormDialog
    │       ├── landing/                      # LandingPage
    │       ├── shell/                        # MainShellPage (NavigationRail / BottomNav)
    │       ├── vehicles/                     # VehiclePage, VehicleFormDialog, VehicleDetailDialog
    │       └── widgets/                      # StatusBadge, DashboardChartsSection, ConfirmDeleteDialog
    └── test/
```

---

## Run locally

### Prerequisites

- Java 21
- Maven 3.9.x
- Flutter SDK with web support
- Chrome
- Bash (Git Bash on Windows)
- PostgreSQL (local server or Neon hosted PostgreSQL)

### Configure environment

From the repository root, copy the example and edit `.env`:

```bash
cp .env-example .env
```

Set the database connection, JWT secret, and administrator login in `.env`:

```dotenv
DB_HOST=localhost
DB_PORT=5432
DB_NAME=vmsdb
DB_USERNAME=postgres
DB_PASSWORD="your-local-postgres-password"

JWT_SECRET="replace-with-a-random-secret-at-least-32-characters-long"
ADMIN_USERNAME=fleetadmin
ADMIN_PASSWORD="choose-a-unique-password-at-least-12-characters"

API_BASE_URL=http://localhost:8081/api
CORS_ALLOWED_ORIGINS="https://vms-assignment1.netlify.app,http://localhost:8080"
```

Keep `.env` private; Git ignores it. `ADMIN_PASSWORD` must contain at least 12 characters, and `JWT_SECRET` must contain at least 32 characters.

If Java, Maven, or Flutter are not on `PATH`, set `JAVA_HOME`, `MAVEN_CMD`, and `FLUTTER_CMD` in `.env` (for Git Bash on Windows, use forward-slash paths such as `JAVA_HOME="F:/jdk-21.0.6"` and `MAVEN_CMD="F:/apache-maven/bin/mvn.cmd"`).

To run locally against Neon or another hosted PostgreSQL provider, additionally set `SPRING_DATASOURCE_URL` (a JDBC URL with `sslmode=require`), `SPRING_DATASOURCE_USERNAME`, and `SPRING_DATASOURCE_PASSWORD` in `.env`.

### Start the backend and frontend

Run both together from the repository root:

```bash
bash ./run.sh
```

Or run them separately in two terminals:

```bash
# Terminal 1 — Spring Boot Backend (:8081)
set -a && source .env && set +a
cd vms-backend && "$MAVEN_CMD" spring-boot:run
```

```bash
# Terminal 2 — Flutter Web Frontend (:8080)
cd vms-frontend
flutter pub get
flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=http://localhost:8081/api
```

| Service | Local URL |
|---|---|
| Flutter Web | http://localhost:8080 |
| Backend API | http://localhost:8081/api |

### Run the backend in Docker

`docker compose up --build` runs the backend container. Configure `.env` for a database reachable from the container (`host.docker.internal` for local PostgreSQL, or your Neon URL).

---

## API reference

All endpoints except `/api/auth/**` require an `Authorization: Bearer <JWT>` header.

### Authentication & Dashboard

| Method | Endpoint | Purpose |
|---|---|---|
| `POST` | `/api/auth/login` | Authenticate and receive a JWT |
| `GET` | `/api/dashboard/summary` | Fleet KPIs, driver stats, document expiry alerts, maintenance spend & recent logs |

### Vehicles

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/vehicles` | Paged list with `query`, `status`, `type`, `driverId`, `page`, `size`, `sortBy`, `sortDir` |
| `GET` | `/api/vehicles/all` | Unpaged list of all vehicles |
| `GET` | `/api/vehicles/search?query=...` | Search vehicles across number, brand, model, owner, color, and driver |
| `GET` | `/api/vehicles/{id}` | Get vehicle details including driver & compliance/maintenance counts |
| `POST` | `/api/vehicles` | Create a vehicle |
| `PUT` | `/api/vehicles/{id}` | Update a vehicle |
| `PATCH` | `/api/vehicles/{id}/status` | Update vehicle status (`ACTIVE`, `INACTIVE`, `MAINTENANCE`) |
| `PATCH` | `/api/vehicles/{id}/assign-driver` | Assign or unassign a driver (`{ "driverId": Long \| null }`) |
| `DELETE` | `/api/vehicles/{id}` | Delete a vehicle and its documents/maintenance records |

### Vehicle Documents

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/vehicles/{vehicleId}/documents` | List documents for a vehicle with computed `expiryStatus` & `daysUntilExpiry` |
| `POST` | `/api/vehicles/{vehicleId}/documents` | Upload a document (`multipart/form-data`: `file`, `documentType`, `documentNumber`, `title`, `issueDate`, `expiryDate`, `notes`) |
| `GET` | `/api/documents/{documentId}/download` | Download the uploaded document file |
| `DELETE` | `/api/documents/{documentId}` | Delete a document and its stored file |

### Maintenance History

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/vehicles/{vehicleId}/maintenance` | View maintenance history for a vehicle (newest first) |
| `POST` | `/api/vehicles/{vehicleId}/maintenance` | Add a maintenance record |
| `PUT` | `/api/maintenance/{id}` | Update a maintenance record |
| `DELETE` | `/api/maintenance/{id}` | Delete a maintenance record |

### Drivers

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/drivers` | Paged driver list with `query`, `status`, `page`, `size`, `sortBy`, `sortDir` |
| `GET` | `/api/drivers/all` | Unpaged driver list (used for assignment dropdowns) |
| `GET` | `/api/drivers/{id}` | Get driver details |
| `POST` | `/api/drivers` | Create a driver |
| `PUT` | `/api/drivers/{id}` | Update a driver |
| `DELETE` | `/api/drivers/{id}` | Delete a driver (unassigns any linked vehicles) |

### Validation & Business Rules

- **Vehicle number:** required, 2–50 characters, normalized to uppercase, unique (`409 Conflict` on duplicates).
- **Vehicle status:** `ACTIVE`, `INACTIVE`, or `MAINTENANCE`.
- **Document expiry:** `EXPIRED` if before today, `EXPIRING_SOON` if within `app.document.expiring-soon-days` (default 30 days), `VALID` otherwise. `expiryDate` cannot be earlier than `issueDate`.
- **Driver license number:** required, 3–60 characters, normalized to uppercase, unique (`409 Conflict` on duplicates).
- **Maintenance cost:** required and `>= 0`.

---

## Testing

Run backend unit and integration tests (uses in-memory H2 in PostgreSQL compatibility mode):

```bash
export JAVA_HOME="/f/jdk-21.0.6"
export PATH="$JAVA_HOME/bin:$PATH"
/f/apache-maven/bin/mvn.cmd -f vms-backend/pom.xml clean test
```

Run Flutter static analysis and tests:

```bash
cd vms-frontend
flutter analyze
flutter test
```

---

## Troubleshooting

- **Render reports no open ports:** Confirm `PORT=10000` (or matching port) is set in Render.
- **Render fails while creating `userDetailsService`:** Set non-empty `ADMIN_USERNAME` and `ADMIN_PASSWORD` (at least 12 characters) in Render.
- **Database connection fails:** Verify Neon host, database, role, and password; JDBC URL must include `sslmode=require`.
- **Browser reports a CORS error:** Set `CORS_ALLOWED_ORIGINS` in Render to the exact Netlify origin with no trailing slash.
- **Frontend cannot reach the API:** Verify `API_BASE_URL` points to the public Render URL ending with `/api` and rebuild Netlify.

---

## Architecture decision records

- [ADR 0001: Technology stack selection](docs/adr/0001-technology-stack-selection.md)
- [ADR 0002: Backend architecture pattern](docs/adr/0002-backend-architecture-pattern.md)
- [ADR 0003: Frontend state management](docs/adr/0003-frontend-state-management.md)
- [ADR 0004: Authentication strategy](docs/adr/0004-authentication-strategy.md)
- [ADR 0005: API design conventions](docs/adr/0005-api-design-conventions.md)
- [ADR 0006: Database design](docs/adr/0006-database-design.md)
- [ADR 0007: Frontend architecture pattern](docs/adr/0007-frontend-architecture-pattern.md)

## Security notes

- Keep `.env`, database credentials, admin passwords, and JWT secrets out of Git.
- Uploaded files are stored with sanitized UUID-prefixed filenames and path-traversal checks.
- Restrict `CORS_ALLOWED_ORIGINS` to trusted frontend origins in production.
