# Chapter 4: Design

> **Prepared by:** Mariyam (Student 4) · **Reviewed by:** Iqra Kiran (Student 1)
> **Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
> **Platforms covered:** Web Application (Next.js), Mobile Application (React Native/Expo, Android & iOS) and the web-only Admin console, on one shared FastAPI backend

---

## 4.1 Introduction and System Architecture

This chapter turns the requirement baseline (registry §5–§6: 48 FRs and 11 NFRs) into a buildable design. It covers the architecture, components, deployment, classes, the main runtime interactions, the database, the REST API, the AI algorithms, security and the user interface on both platforms.

> **Input status.** Chapter 2 (SRS) and Chapter 3 (Analysis) are still pending, so this design traces directly to the **FR/NFR IDs in the registry** instead of to use-case IDs. When Chapter 3 publishes its `UC-nn` list, a UC column will be added to Tables 4.13 and 4.16 (the API and traceability tables). No design element depends on a use case that is not already covered by an FR.

### 4.1.1 Design goals

| Goal | Driven by | How the design meets it |
|---|---|---|
| One backend for two clients | TD-01, NFR-09 | A single versioned REST API (`/api/v1`) and one database; web and mobile share TypeScript types and the API client |
| Verified facts only | NFR-05, TD-06 | The AI Camera and the chatbot read facts only from admin-verified rows; models never generate heritage facts on their own |
| Responsive within limits | NFR-01 | Redis caching, PostGIS spatial indexes, AI work isolated in its own service |
| Secure by default | NFR-02, NFR-10 | Argon2id hashes, short-lived JWTs with refresh rotation, RBAC, HTTPS only, photos not stored without consent |
| Bilingual | NFR-04, OBJ-4 | Paired `_en`/`_ur` content columns, i18n string files, RTL layout (TD-14) |
| Near-zero cost | NFR-11 | Open-source stack, free external services (OSM, OSRM, Open-Meteo), one VM with Docker Compose |
| Horizontal scaling | NFR-07 | Stateless API containers; sessions live in JWTs and Redis, not in server memory |

### 4.1.2 Architectural style

The system uses a **layered client–server architecture** with a separate AI service. Each layer talks only to the layer below it:

1. **Presentation layer:** the Next.js web application (tourist pages and the `/admin` console) and the Expo mobile application.
2. **Edge layer:** Nginx terminates HTTPS, applies rate limits and serves uploaded media.
3. **Application layer:** FastAPI, split internally into *routers* (HTTP and validation), *services* (business rules) and *repositories* (database access through SQLAlchemy).
4. **AI service layer:** a second FastAPI process on the internal network only. It hosts the landmark classifier, the chatbot agent and the recommendation/itinerary engine. Keeping it separate means a slow model cannot block ordinary API requests, and it can later move to a GPU machine without changing the clients.
5. **Data layer:** PostgreSQL 16 with PostGIS, Redis, the FAISS vector index, and volumes for model weights and media.

![Figure 4.1: Layered system architecture](../diagrams/rendered/ch4-architecture.png)

**Why not microservices?** A team of four with a seven-month plan gains little from many independently deployed services. A modular monolith (the API) plus one AI service keeps deployment simple while still isolating the heavy, slow parts.

---

## 4.2 Component Design and Monorepo Structure

The code is organized as a **monorepo** (TD-03, now accepted). Figure 4.2 shows the components and their dependencies.

![Figure 4.2: Component diagram and monorepo structure](../diagrams/rendered/ch4-components.png)

```
ghoomo-hamary-sang/
├── apps/
│   ├── web/                 # Next.js 14 (App Router), Tailwind; tourist UI + /admin console
│   └── mobile/              # Expo (React Native), Expo Router, MapLibre RN, Expo Camera/Location
├── packages/
│   ├── shared/              # TS types generated from OpenAPI, typed API client, Zod schemas, i18n strings (en.json, ur.json)
│   └── ui-tokens/           # colours, spacing, typography, RTL helpers used by both apps
├── services/
│   ├── api/                 # FastAPI: app/routers, app/services, app/repositories, app/models, app/schemas, alembic/
│   └── ai/                  # FastAPI (internal): recognition/, chatbot/, recommender/, indexer/, models/
├── infra/
│   ├── docker-compose.yml   # nginx, web, api, ai, postgres, redis
│   ├── nginx.conf
│   └── db/schema.sql, seed/ # = docs/04-chapter4-design/schema.sql
└── .github/workflows/       # lint, type-check, tests, image build
```

**Table 4.1: Backend components and the modules they implement**

| Component (`services/api/app/…`) | Responsibility | Modules / FRs |
|---|---|---|
| `auth` | Register, login, refresh, logout, password reset, token issue and revocation | MOD-01: FR-01-01..03 |
| `users` | Profile, interests, preferred language | MOD-01: FR-01-04 |
| `places`, `destinations` | Search, filters, details, favorites, nearby (PostGIS) | MOD-02, MOD-06: FR-02-01..04, FR-06-01, FR-06-02 |
| `trips` | Trip CRUD, itinerary generation and editing, routes | MOD-03: FR-03-01..04, FR-06-03 |
| `budget` | Cost estimate, budget, expenses, overspend alert, packages | MOD-04: FR-04-01..04 |
| `services` | Restaurants, activities, rentals, accommodation, tour packages | MOD-05: FR-05-01..04 |
| `bookings`, `reviews`, `videos` | Booking records, ratings and reviews, guide videos | MOD-10: FR-10-01..04 |
| `safety`, `weather`, `routing` | Safety info; proxies for Open-Meteo and OSRM with Redis caching | MOD-11, MOD-06: FR-11-01, FR-11-02, FR-06-03 |
| `ai_gateway` | Validates uploads and chat requests, calls the AI service, writes logs | MOD-07, MOD-08, MOD-09: FR-07-01..05, FR-08-01..04, FR-09-01, FR-09-02 |
| `admin` | All admin CRUD, heritage verification, moderation, users, index rebuild | MOD-12: FR-12-01..06 |
| `i18n` (cross-cutting) | Picks `_en`/`_ur` fields from the `Accept-Language` header | MOD-11: FR-11-03 |

**Shared client package.** `packages/shared` contains the request/response types, generated from FastAPI's OpenAPI document with `openapi-typescript`, and one `ApiClient` that handles base URL, auth headers and the refresh-and-retry flow (§4.5.4). Web and mobile import the same client, so an API change is a compile error in both apps rather than a runtime bug in one (NFR-09).

---

## 4.3 Deployment Design

![Figure 4.3: Deployment diagram](../diagrams/rendered/ch4-deployment.png)

**Table 4.2: Deployment nodes**

| Node / container | Technology | Exposed | Notes |
|---|---|---|---|
| `nginx` | Nginx + Let's Encrypt | 443 (public), 80 → 443 redirect | TLS 1.2+, HSTS, gzip, 5 MB upload limit, rate limit per IP |
| `web` | Next.js server (Node 20) | internal :3000 | Server-side rendering for SEO and fast first load |
| `api` | FastAPI on Uvicorn/Gunicorn (Python 3.11) | internal :8000 | Stateless; `docker compose up --scale api=N` (NFR-07) |
| `ai` | FastAPI + PyTorch + FAISS | internal :8100 only | Loads the model and index at start-up; CPU by default, GPU optional |
| `postgres` | PostgreSQL 16 + PostGIS 3 | data network only | Daily `pg_dump` backup to object storage |
| `redis` | Redis 7 | data network only | Cache, rate-limit counters, weather/route cache |
| Volumes | `pgdata`, `redisdata`, `media`, `models`, `faiss` | – | Survive container restarts and upgrades |
| Host | AWS EC2 or GCP Compute Engine (student credits), Ubuntu LTS, e.g. 4 vCPU / 8 GB | – | One VM is enough for the FYP evaluation load |

**Mobile distribution.** For the demonstration the app runs through **Expo Go** or an Android **APK** built with EAS Build. Publishing to Google Play or the App Store is optional (Chapter 1 §1.10.3). The app reads the API base URL from its build configuration, so the same build can point at a local or cloud backend.

**Environments.** *Local:* `docker compose up` on each student's machine with seed data. *Staging/demo:* the cloud VM. Secrets (JWT keys, database password, SMTP password) are passed as environment variables from a `.env` file that is never committed.

---

