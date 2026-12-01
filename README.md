<div align="center">

# Stark Group Vehicle Management System

**A full-stack fleet administration app built with Flutter Web and Spring Boot.**

Assignment 1 for the Datavvy Academy course *Build a Full-Stack Web App with Flutter & Spring Boot*.

[Live application](https://vms-assignment1.netlify.app/) · [Video demo](https://github.com/user-attachments/assets/c17bb439-bb75-4b62-8ce6-d76c799eb74d)

</div>

## Overview

The Vehicle Management System (VMS) provides an authenticated interface for managing a vehicle fleet. Users can register, search, update, and delete vehicles through a responsive Flutter Web application. A Spring Boot REST API enforces authentication and business rules and stores records in PostgreSQL.

## Features

- JWT-based administrator login
- Responsive dashboard with desktop table and mobile cards
- Vehicle create, read, update, and delete operations
- Search by vehicle number, brand, model, owner, or color
- Duplicate vehicle-number validation
- Client-side pagination with selectable page sizes
- Manufacturing year and registration date pickers
- Active/inactive vehicle status
- Dark and light themes
- PostgreSQL persistence and repeatable sample-data seeding

## Technology stack

| Area | Technologies |
|---|---|
| Frontend | Flutter Web, Dart, `flutter_bloc` / Cubit, Dio |
| Frontend architecture | Clean Architecture |
| Backend | Java 21, Spring Boot 3.2.5, Spring Security, Spring Data JPA |
| API and authentication | REST / JSON, JWT |
| Database | PostgreSQL, Neon |
| ORM | Hibernate |
| Build tools | Maven 3.9.x, Flutter SDK |
| Frontend hosting | Netlify |
| Backend hosting | Render Web Service using Docker |
| Local container workflow | Docker, Docker Compose |
| Source control / deploy trigger | GitHub |

## Architecture

```mermaid
flowchart LR
    Browser[User browser]
    Netlify[Netlify<br/>Flutter Web]
    Render[Render<br/>Spring Boot REST API]
    Neon[(Neon<br/>PostgreSQL)]

    Browser -->|HTTPS| Netlify
    Netlify -->|JSON API + JWT| Render
    Render -->|JDBC over TLS| Neon
```

```mermaid
flowchart TB
    subgraph Frontend[Flutter Web - Clean Architecture]
        UI[Pages and widgets] --> Cubit[ Cubits ]
        Cubit --> Domain[Domain repositories]
        Domain --> Data[Data repositories]
        Data --> Remote[Remote data sources]
    end
    Remote -->|Dio / REST| API[Spring Boot controllers]
    API --> Service[Service layer]
    Service --> Repository[Spring Data JPA repository]
    Repository --> DB[(PostgreSQL)]
    API -. Login returns JWT .-> Cubit
    Cubit -. Bearer token on protected calls .-> API
```

## Screenshots

### Landing page

<img width="1912" height="913" alt="Landing page" src="https://github.com/user-attachments/assets/98194c5a-2ffb-4b08-b4b2-ac434241e04d" />

### Login validation

<img width="1920" height="877" alt="Login validation" src="https://github.com/user-attachments/assets/a470de13-62a8-4929-afa1-1aa2b0bbea80" />

### Dashboard and pagination

<img width="1235" height="856" alt="Dashboard with pagination" src="https://github.com/user-attachments/assets/ca60fe02-f0df-426f-9539-2932faf94928" />

<img width="1918" height="916" alt="Vehicle dashboard" src="https://github.com/user-attachments/assets/3e08823e-a2a2-4048-b56b-9439bab4a7c4" />

### Dark mode

<img width="1666" height="818" alt="Dark mode" src="https://github.com/user-attachments/assets/3fae6090-c143-4eb5-8845-0255bf9c64e4" />

### Vehicle management

<img width="1682" height="713" alt="Register vehicle" src="https://github.com/user-attachments/assets/c867443d-ccea-41ab-891d-b7b863ef84c2" />

<img width="1752" height="791" alt="Edit vehicle" src="https://github.com/user-attachments/assets/a4caeb07-1702-4969-93c0-456a073b7216" />

### Search and responsive layout

<img width="1588" height="807" alt="Search vehicles" src="https://github.com/user-attachments/assets/9c5d35bc-bd74-4a3c-87ab-42a37a5bca97" />

<img width="456" height="808" alt="Responsive mobile layout" src="https://github.com/user-attachments/assets/9396151e-1ad1-482c-b4b3-33731b64b954" />

## Repository layout

```text
assignment1/
├── .env-example
├── Dockerfile
├── compose.yaml
├── run.sh
├── docs/adr/                         # Architecture decision records
├── vms-backend/
│   ├── pom.xml
│   └── src/
│       ├── main/java/com/starkgroup/vms/
│       │   ├── config/               # Security, CORS, web configuration
│       │   ├── controller/
│       │   ├── dto/
│       │   ├── entity/
│       │   ├── exception/
│       │   ├── repository/
│       │   ├── security/             # JWT authentication
│       │   └── service/
│       ├── main/resources/
│       │   ├── application.properties
│       │   └── data.sql
│       └── test/java/
└── vms-frontend/
    ├── web/_redirects                # Netlify Flutter route fallback
    ├── pubspec.yaml
    ├── lib/
    │   ├── core/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    └── test/
```

## Run locally

### Prerequisites

- Java 21
- Maven 3.9.x
- Flutter SDK with web support
- Chrome
- Bash (Git Bash on Windows)
- PostgreSQL (local server for the default local setup)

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

Keep `.env` private; Git ignores it. Never commit database credentials or application secrets. `ADMIN_PASSWORD` must contain at least 12 characters, and `JWT_SECRET` must contain at least 32 characters.

If Java, Maven, or Flutter are not on `PATH`, set `JAVA_HOME`, `MAVEN_CMD`, and `FLUTTER_CMD` in `.env`. For Git Bash on Windows, use forward-slash paths, for example `JAVA_HOME="F:/jdk-21"` and `MAVEN_CMD=" F:/apache-maven/bin/mvn.cmd"`.

Create a PostgreSQL database named `vmsdb` (or set another `DB_NAME`). On startup, Hibernate updates the schema and `data.sql` seeds sample vehicles.

To run locally against Neon or another hosted PostgreSQL provider, additionally set `SPRING_DATASOURCE_URL` (a JDBC URL with `sslmode=require`), `SPRING_DATASOURCE_USERNAME`, and `SPRING_DATASOURCE_PASSWORD` in `.env`. Keep `DB_PASSWORD` non-empty as well because the launcher validates it.

### Start the backend and frontend

Run from the repository root:

```bash
bash ./run.sh
```

The script loads `.env`, fetches Flutter packages, starts Spring Boot and Flutter Web, and stops both processes when you press **Ctrl+C**.

| Service | Local URL |
|---|---|
| Flutter Web | http://localhost:8080 |
| Backend API | http://localhost:8081/api |

### Run the backend in Docker

`docker compose up --build` runs the backend container only. Configure `.env` for a database reachable from the container; for PostgreSQL running on the same host, use `host.docker.internal` for `DB_HOST`. Ensure Docker Desktop is running with its Linux engine enabled.

## Deployment technologies

| Technology | Use in this project |
|---|---|
| Netlify | Hosts the Flutter Web frontend |
| Render | Hosts the Spring Boot backend as a Docker Web Service |
| Docker | Packages the backend for deployment |
| Neon | Provides the managed PostgreSQL database |
| GitHub | Stores the source repository and triggers deployments |

## API reference

All vehicle endpoints require an `Authorization: Bearer <JWT>` header.

| Method | Endpoint | Purpose |
|---|---|---|
| `POST` | `/api/auth/login` | Authenticate and receive a JWT |
| `GET` | `/api/vehicles` | List vehicles |
| `GET` | `/api/vehicles/{id}` | Get a vehicle |
| `POST` | `/api/vehicles` | Create a vehicle |
| `PUT` | `/api/vehicles/{id}` | Update a vehicle |
| `DELETE` | `/api/vehicles/{id}` | Delete a vehicle |
| `GET` | `/api/vehicles/search?query=Audi` | Search vehicles |

### Vehicle rules

- Vehicle number is required, 2–50 characters, normalized to uppercase, and unique.
- Brand, model, color, and owner are required.
- Manufacturing year must be between 1886 and 2100.
- Vehicle type, status, and registration date are required.
- Duplicate vehicle numbers return HTTP `409 Conflict`.

## Testing

Run backend tests from the repository root in Bash:

```bash
set -a
source .env
set +a
"$MAVEN_CMD" -f vms-backend/pom.xml clean test
```

Run Flutter checks:

```bash
(
  cd vms-frontend
  "$FLUTTER_CMD" analyze
  "$FLUTTER_CMD" test
)
```

## Troubleshooting

### Render reports no open ports

Check the Render environment and confirm `PORT=10000` is set. Verify startup logs show Tomcat binding to that same port; the application is configured to read `PORT`.

### Render fails while creating `userDetailsService`

Set non-empty `ADMIN_USERNAME` and `ADMIN_PASSWORD` in Render. The password must have at least 12 characters. Local `.env` values are not automatically available to Render.

### Database authentication or connection fails

Verify the Neon host, database, role, and password in Render. The JDBC URL must use `sslmode=require`. Rotate any database password that has been exposed and update the Render environment value.

### Browser reports a CORS error

Set `CORS_ALLOWED_ORIGINS` in Render to the exact Netlify origin, with no path or trailing slash, for example `https://vms-assignment1.netlify.app`. Redeploy the backend after changing it.

### Netlify build fails cloning Flutter

Use the Flutter SDK-reuse build command in the Netlify section above. If needed, retry once with **Clear cache and deploy site**.

### Frontend cannot reach the API

Check that Netlify’s `API_BASE_URL` is the public Render URL ending with `/api`, then trigger a new Netlify build.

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
- Use unique, strong passwords for the admin account and database.
- Restrict CORS to trusted frontend origins.
- For a production system, replace the single in-memory administrator with persistent user management, adopt database migrations, and review token storage and authorization policies.
