# Chapter 4: Design

> **Prepared by:** Mariyam (Student 4) · **Reviewed by:** Iqra Kiran (Student 1), 2026-12-21
> **Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
> **Platforms covered:** Web Application (Next.js), Mobile Application (React Native/Expo, Android & iOS) and the web-only Admin console, on one shared FastAPI backend

---

## 4.1 Introduction and System Architecture

This chapter turns the requirement baseline (registry §5–§6: 48 FRs and 11 NFRs) into a buildable design. It covers the architecture, components, deployment, classes, the main runtime interactions, the database, the REST API, the AI algorithms, security and the user interface on both platforms.

> **Input status.** This design traces to the **FR/NFR IDs in the registry** and to the **use cases UC-01..UC-34 of Chapter 3** (registry §7, §3.8). Table 4.12 (REST endpoints) and Table 4.14 (modules → design elements) carry a UC column, so every endpoint and module maps to at least one use case and all 34 use cases are covered. Chapter 2 (SRS) was finalized on 2026-12-21 without changing any FR/NFR ID, so the traceability in this chapter still holds; its measurable NFR fit criteria (Ch2 §2.5) match the limits designed here.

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

## 4.4 Detailed Class Design

The class design has two views: the **domain model** (entities with their attributes, operations and associations) and the **service layer** (classes that carry the business logic).

### 4.4.1 Domain classes

![Figure 4.4: Domain class diagram](../diagrams/rendered/ch4-class-domain.png)

Key design choices:

- **`Place` and `HeritageInfo` are separate.** Every landmark is a place, but only some places have verified heritage content. `HeritageInfo.modelLabel` is the link between the recognition model's output class and the database (TD-06).
- **`Service` is one class with a `type`** (restaurant, café, activity, rental, accommodation) instead of five classes. They share almost all attributes; type-specific details (cuisine, vehicle type) go into a JSON `attributes` field.
- **`Budget` belongs to exactly one `Trip`** and holds both the total and the per-category estimates. `Expense` rows are compared with these to compute `spent()` and `isOverspent()` (FR-04-03).
- **`ItineraryItem` points to a `Place`, a `Service`, or a custom title**, so a user can add a stop that is not in the catalogue (FR-03-03).
- **`Review` targets either a place or a service**, never both (enforced in the database).

### 4.4.2 Service-layer classes

![Figure 4.5: Service-layer class diagram](../diagrams/rendered/ch4-class-services.png)

**Table 4.3: Main service-layer classes**

| Class | Runs in | Responsibility |
|---|---|---|
| `AuthService`, `TokenService` | api | Account lifecycle, JWT issue/verify, refresh-token rotation and revocation |
| `PlaceService` | api | Keyword + filter search (pg_trgm), details in the requested language, PostGIS nearby queries, favorites |
| `TripService` | api | Orchestrates trip creation and itinerary generation (§4.5.3) |
| `BudgetService` | api | Category cost estimate, budget vs spent summary, overspend alert, budget packages |
| `RecognitionService` | api | Validates the image, calls the classifier, applies the threshold, loads verified heritage info, logs |
| `ChatService` | api | Session handling, caching, persistence of messages |
| `RecommendationService` | api | Home-screen recommendations |
| `AdminService` | api | Admin CRUD, verification (second admin must verify, TD-20), moderation, index rebuild |
| `WeatherClient`, `RoutingClient` | api | Wrap Open-Meteo and OSRM with timeouts and Redis caching (TD-13) |
| `LandmarkClassifier` | ai | Loads the fine-tuned model; preprocesses and predicts top-k labels |
| `ChatbotAgent`, `Retriever`, `LLMGenerator` | ai | RAG pipeline (§4.8.2) |
| `Recommender`, `ItineraryPlanner` | ai | Scoring, budget fitting, day clustering and ordering (§4.8.3) |
| `Repository<T>` | api | Generic data-access interface implemented per entity with SQLAlchemy |

---

## 4.5 Design Sequence Diagrams

The four interactions below are the most complex in the system and involve both clients, the API, the AI service and the database.

### 4.5.1 AI Camera: landmark recognition pipeline (FR-07-01..05)

![Figure 4.6: Sequence diagram, AI Camera recognition](../diagrams/rendered/ch4-seq-ai-camera.png)

- **Mobile** captures with Expo Camera (or picks from the gallery); **web** uses a file input or the webcam through `getUserMedia`. Both resize the image on the device before upload, which keeps uploads small on mobile data and helps meet the 10 s limit (NFR-01).
- The decision rule (confidence ≥ 0.70 **and** a margin of ≥ 0.15 over the second label) is explained in §4.8.1.
- A prediction is only shown if a **verified** `heritage_info` row exists for that label. An unverified landmark is treated as "not supported" (NFR-05).

### 4.5.2 Chatbot with retrieval-augmented generation (FR-08-01..04)

![Figure 4.7: Sequence diagram, chatbot RAG](../diagrams/rendered/ch4-seq-chatbot-rag.png)

The agent always retrieves before it generates. If retrieval finds nothing relevant (best similarity below 0.35), it says so instead of letting the language model guess. Guests can use the chatbot, but only logged-in users get stored history (FR-08-04, TD-12).

### 4.5.3 Itinerary and budget generation (FR-03-01, FR-03-02, FR-04-01, FR-04-04, FR-09-01)

![Figure 4.8: Sequence diagram, itinerary and budget generation](../diagrams/rendered/ch4-seq-itinerary-budget.png)

The budget is planned in two parts: **fixed costs** (transport fare, accommodation × nights, food × days × travellers) are reserved first, and only the **remainder** is spent on paid places and activities. This keeps the plan inside the user's budget, which is the main point of OBJ-1.

### 4.5.4 Login and token refresh (FR-01-02, NFR-02)

![Figure 4.9: Sequence diagram, login and token refresh](../diagrams/rendered/ch4-seq-auth-refresh.png)

Refresh tokens are **rotated** on every use. If an old (already rotated) token is presented again, that suggests it was stolen, so all of the user's refresh tokens are revoked and both devices must log in again.

---

## 4.6 Database Design

### 4.6.1 Entity–relationship diagram

The logical design was produced from the domain classes (§4.4.1) and normalized to third normal form. Many-to-many relationships (user ↔ interest, trip ↔ interest, user ↔ favorite place) became junction tables. The ERD below shows all 26 tables and their relationships, with the key columns of the main tables. The complete column list is in the data dictionary (§4.6.3) and in `schema.sql`.

![Figure 4.10: Entity–relationship diagram](../diagrams/rendered/ch4-erd.png)

### 4.6.2 Final entity list

This list **finalizes registry §8**. Five entities were added to the Chapter 1 candidate list, and the naming rule for tables is fixed.

**Table 4.4: Final entities**

| Entity (registry) | Table | Module | Change from Chapter 1 |
|---|---|---|---|
| `User` | `app_user` | MOD-01 | Renamed table (`user` is reserved in PostgreSQL) |
| `RefreshToken` | `refresh_token` | MOD-01 | **New**: needed for logout and refresh rotation (TD-05) |
| `PasswordResetToken` | `password_reset_token` | MOD-01 | **New**: needed for FR-01-03 |
| `Category` | `category` | MOD-02 | – |
| `UserInterest` | `user_interest` | MOD-01 | – |
| `Destination` | `destination` | MOD-02 | **New**: city/area that groups places, services, safety info and fares (FR-02-02, FR-11-01) |
| `Place` | `place` | MOD-02 | – |
| `PlaceImage` | `place_image` | MOD-02 | – |
| `Favorite` | `favorite` | MOD-02 | – |
| `HeritageInfo` | `heritage_info` | MOD-07 | – |
| `LandmarkReferenceImage` | `landmark_reference_image` | MOD-07, MOD-12 | – |
| `RecognitionLog` | `recognition_log` | MOD-07 | – |
| `Service` | `service` | MOD-05 | Covers restaurant, café, activity, rental **and accommodation** |
| `TourPackage` | `tour_package` | MOD-05 | – |
| `TransportFare` | `transport_fare` | MOD-04 | **New**: inter-city fares for the transport part of the cost estimate (FR-04-01) |
| `Trip` | `trip` | MOD-03 | – |
| `TripInterest` | `trip_interest` | MOD-03 | **New**: interests chosen for one trip (FR-03-01) |
| `ItineraryItem` | `itinerary_item` | MOD-03 | – |
| `Budget` | `budget` | MOD-04 | – |
| `Expense` | `expense` | MOD-04 | – |
| `Review` | `review` | MOD-10 | – |
| `BookingRecord` | `booking_record` | MOD-10 | – |
| `GuideVideo` | `guide_video` | MOD-10 | – |
| `SafetyInfo` | `safety_info` | MOD-11 | – |
| `ChatSession` | `chat_session` | MOD-08 | – |
| `ChatMessage` | `chat_message` | MOD-08 | – |

Weather is not stored; it is fetched live and cached in Redis for 30 minutes (TD-13). The view `place_rating` computes average ratings from visible reviews (FR-10-03).

### 4.6.3 Data dictionary

Conventions used in every table: primary keys are `UUID` (generated by `gen_random_uuid()`) except for small lookup tables, which use `SERIAL`. Money is `NUMERIC(10,2)` in Pakistani rupees. Coordinates are `GEOGRAPHY(Point, 4326)`, so distances come out in metres. Timestamps are `TIMESTAMPTZ`. Bilingual text uses `_en` (required) and `_ur` (optional, falls back to English) columns. **PK** = primary key, **FK** = foreign key, **UK** = unique, **NN** = not null.

**Table 4.5: `app_user`**

| Column | Type | Constraints | Description |
|---|---|---|---|
| id | UUID | PK | User identifier |
| full_name | VARCHAR(100) | NN | Display name |
| email | VARCHAR(255) | NN, UK | Login name |
| password_hash | VARCHAR(255) | NN | Argon2id hash; the password itself is never stored |
| age | SMALLINT | 10–120 | Used for recommendations (proposal: "age and travel interests") |
| preferred_language | app_language | NN, default `en` | `en` or `ur` (FR-01-04) |
| role | user_role | NN, default `user` | `user` or `admin` (RBAC) |
| is_active | BOOLEAN | NN, default true | Admin can block an account (FR-12-05) |
| created_at, updated_at | TIMESTAMPTZ | NN | Audit timestamps |

**Table 4.6: `refresh_token` and `password_reset_token`**

| Table.column | Type | Constraints | Description |
|---|---|---|---|
| refresh_token.jti | UUID | PK | Token ID carried inside the refresh JWT |
| refresh_token.user_id | UUID | FK → app_user, NN | Owner |
| refresh_token.token_hash | VARCHAR(128) | NN | SHA-256 of the token (a database leak does not expose usable tokens) |
| refresh_token.client | VARCHAR(10) | `web` / `mobile` | Lets a user log out of one device |
| refresh_token.expires_at / revoked_at | TIMESTAMPTZ | expires NN | 7-day lifetime; set `revoked_at` on logout or rotation |
| password_reset_token.token_hash | VARCHAR(128) | NN | Hash of the emailed one-time token |
| password_reset_token.expires_at / used_at | TIMESTAMPTZ | expires NN | 30-minute lifetime, single use |

**Table 4.7: `destination`, `category`, `place`, `place_image`, `favorite`, `user_interest`**

| Table.column | Type | Constraints | Description |
|---|---|---|---|
| destination.id | SERIAL | PK | City or area (e.g. Lahore, Hunza) |
| destination.name_en / name_ur | VARCHAR(100) | NN; name_en UK | Bilingual name |
| destination.province | VARCHAR(60) | NN | Province or region |
| destination.location | GEOGRAPHY(Point) | NN | Centre point for maps and weather |
| destination.avg_food_cost_day_pkr | NUMERIC(10,2) | – | Daily food cost per person for estimates |
| destination.is_published | BOOLEAN | NN | Hidden until the admin publishes it |
| category.id / slug | SERIAL / VARCHAR(50) | PK / UK | Interest category (heritage, nature, food, adventure, religious, shopping …) |
| category.name_en / name_ur / icon | VARCHAR | NN | Label and icon name |
| place.id | UUID | PK | Place identifier |
| place.destination_id / category_id | INT | FK, NN | Where it is and what kind of place it is |
| place.name_en / name_ur | VARCHAR(150) | NN | Bilingual name; `name_en` has a trigram index for fuzzy search |
| place.description_en / description_ur | TEXT | en NN | Description |
| place.address | VARCHAR(255) | – | Postal address |
| place.location | GEOGRAPHY(Point) | NN, GiST index | Used for maps, nearby and routing |
| place.opening_hours | VARCHAR(120) | – | OSM opening-hours syntax, read by the itinerary planner |
| place.entry_fee_pkr | NUMERIC(10,2) | NN, default 0 | Estimated entry cost (FR-02-03) |
| place.avg_visit_minutes | SMALLINT | NN, default 60 | Used to fill itinerary days |
| place.is_published | BOOLEAN | NN | Only published places are visible to users |
| place.created_by | UUID | FK → app_user | Admin who added it |
| place_image.place_id / url / caption / credit / sort_order | – | FK NN, url NN | Gallery images with licence credit |
| favorite (user_id, place_id) | UUID, UUID | composite PK, FKs | Saved places (FR-02-04) |
| user_interest (user_id, category_id) | UUID, INT | composite PK, FKs | Profile interests (FR-01-01, FR-01-04) |

**Table 4.8: AI Camera tables**

| Table.column | Type | Constraints | Description |
|---|---|---|---|
| heritage_info.place_id | UUID | FK → place, NN, UK | One heritage record per place |
| heritage_info.model_label | VARCHAR(80) | NN, UK | Class name the classifier outputs, e.g. `badshahi_mosque` |
| heritage_info.built_period | VARCHAR(100) | – | e.g. "1671–1673, Mughal era" |
| heritage_info.history_en/ur, significance_en/ur | TEXT | en NN | Verified narrative |
| heritage_info.key_facts | JSONB | NN | List of bilingual short facts |
| heritage_info.sources | TEXT | NN | References used to verify the content |
| heritage_info.submitted_by | UUID | FK → app_user | Admin who last submitted the content for verification |
| heritage_info.status | heritage_status | NN, default `draft` | `draft` → `pending_verification` → `verified` → `archived` (Ch3 §3.7.3); restore returns an archived record to `draft` |
| heritage_info.pending_content / rejection_reason | JSONB / VARCHAR(300) | – | An edit of a verified record waits in `pending_content` while the live columns keep the last verified version (UC-30 ext. 4a); the reason is stored when a second admin rejects |
| heritage_info.is_verified / verified_by / verified_at | BOOLEAN / UUID / TIMESTAMPTZ | verified NN; CHECK verified_by ≠ submitted_by | `is_verified` = a verified version is live; only these rows are ever returned (NFR-05); CHECK: archived rows are never verified; the verifier must be a second admin (TD-20) |
| landmark_reference_image.heritage_info_id | UUID | FK, NN | Landmark the photo shows |
| landmark_reference_image.file_path / split / licence | – | NN | Training-set file, `train`/`validation`/`test`, image licence |
| recognition_log.user_id | UUID | FK, nullable | NULL for guest use |
| recognition_log.place_id / predicted_label / confidence | – | confidence 0–1 | Model output |
| recognition_log.recognized | BOOLEAN | NN | Whether a result was shown |
| recognition_log.client | VARCHAR(10) | `web`/`mobile` | Platform statistics |
| recognition_log.image_stored / image_path | BOOLEAN / VARCHAR | path only if stored | Photo kept only with consent (NFR-10) |
| recognition_log.latency_ms | INT | – | Monitors NFR-01 |

**Table 4.9: Services, packages and fares**

| Table.column | Type | Constraints | Description |
|---|---|---|---|
| service.type | service_type | NN | restaurant, cafe, activity, rental, accommodation |
| service.destination_id | INT | FK, NN | Location grouping |
| service.name_en/ur, description_en/ur | VARCHAR/TEXT | name_en NN | Bilingual text |
| service.location / address / phone | – | GiST index on location | For maps, "call" and "open in maps" |
| service.price_min_pkr / price_max_pkr / price_unit | NUMERIC / VARCHAR | max ≥ min | Price range and unit (per person, per night, per day) |
| service.attributes | JSONB | NN | Cuisine, vehicle type, seats, star rating … |
| tour_package.title_en/ur, operator_name | VARCHAR(150) | title_en NN | Package name and operator |
| tour_package.duration_days / price_pkr | SMALLINT / NUMERIC | NN, days > 0 | Used to match packages to budget and days (FR-04-04) |
| tour_package.inclusions_en/ur, contact | TEXT / VARCHAR | – | What is included; how to contact the operator |
| transport_fare.from/to_destination_id, mode | INT, INT, transport_mode | UK (from, to, mode) | Route and mode (bus, train, air, car) |
| transport_fare.fare_min_pkr / fare_max_pkr / duration_hours | NUMERIC | fares NN | One-way fare range per person |

**Table 4.10: Trip, itinerary, budget and expense**

| Table.column | Type | Constraints | Description |
|---|---|---|---|
| trip.user_id / destination_id | UUID / INT | FK, NN | Owner and main destination |
| trip.origin_destination_id | INT | FK, nullable | Where the trip starts (for the transport fare) |
| trip.title / start_date / duration_days / travellers | – | 1–30 days, 1–20 travellers | Trip parameters (FR-03-01) |
| trip.status | trip_status | NN | draft → planned → ongoing → completed |
| trip_interest (trip_id, category_id) | – | composite PK | Interests for this trip |
| itinerary_item.trip_id / day_number / position | UUID / SMALLINT | UK (trip, day, position) | Ordered stops per day |
| itinerary_item.place_id / service_id / custom_title | – | at least one not null | What the stop is |
| itinerary_item.start_time / duration_minutes / estimated_cost_pkr / note | – | cost NN | Schedule and cost of the stop |
| budget.trip_id | UUID | FK, NN, UK | One budget per trip |
| budget.total_pkr | NUMERIC | NN, ≥ 0 | User's budget (FR-04-02) |
| budget.transport/accommodation/food/activities_pkr | NUMERIC | NN | Category estimates (FR-04-01) |
| budget.alert_threshold | NUMERIC(3,2) | 0.5–1.0, default 0.90 | Alert when spending reaches this share of the budget (FR-04-03) |
| expense.budget_id / category / amount_pkr / spent_on / note | – | amount > 0 | Recorded spending |

**Table 4.11: Reviews, bookings, videos, safety and chat**

| Table.column | Type | Constraints | Description |
|---|---|---|---|
| review.user_id | UUID | FK, NN | Author |
| review.place_id / service_id | UUID | exactly one not null | Review target |
| review.rating / comment | SMALLINT / VARCHAR(1000) | rating 1–5 | One review per user per target (partial unique indexes) |
| review.status | review_status | NN, default `visible` | `visible` or `hidden`. Reviews are post-moderated: shown at once, and an admin can hide or restore them (FR-12-05, TD-22) |
| booking_record.user_id / trip_id | UUID | user NN | Owner and optional trip |
| booking_record.type / service_id / tour_package_id / title | – | type, title NN | What was booked (record only, no payment) |
| booking_record.booking_date / reference / amount_pkr / status / notes | – | date NN | Reservation details (FR-10-04). *Completed* (Ch3 §3.7.2) is not stored: it is derived when `booking_date` has passed and the status is not `cancelled` |
| guide_video.place_id / destination_id | – | at least one not null | What the video is about |
| guide_video.title / url / language / duration_sec / is_published | – | title, url NN | Video metadata (FR-10-01) |
| safety_info.destination_id | INT | nullable (NULL = national) | Scope |
| safety_info.type | safety_type | NN | helpline, police, hospital, rescue, tourist_police, advisory |
| safety_info.name_en/ur, phone, address, location, details_en/ur | – | name_en NN | Contact details (FR-11-01) |
| chat_session.user_id / title / language / started_at | – | user NN | Conversation (FR-08-04) |
| chat_message.session_id / sender / content / source_refs / created_at | – | NN | One message; `source_refs` lists the records the answer used |

### 4.6.4 SQL schema

The full DDL is in [`schema.sql`](schema.sql) (26 tables, 13 enumerated types, 1 view). It includes the indexes that matter for performance (NFR-01):

- **GiST** indexes on `place.location` and `service.location` for "nearby" queries such as `ST_DWithin(location, ST_MakePoint(:lon, :lat)::geography, :radius_m)`;
- a **trigram GIN** index on `place.name_en` for typo-tolerant keyword search;
- composite indexes on `(destination_id, category_id)` and `(destination_id, type)` for the filter panels;
- **CHECK** constraints that enforce business rules in the database (rating 1–5, positive expenses, exactly one review target, photo path only when consent was given).

Migrations are managed with **Alembic**; `schema.sql` is the reviewed baseline that the first migration reproduces.

---

## 4.7 REST API Design

### 4.7.1 Conventions

| Aspect | Design |
|---|---|
| Base URL | `https://<host>/api/v1` (versioned so the mobile app keeps working while the web app is updated) |
| Format | JSON, UTF-8; images as `multipart/form-data` |
| Authentication | `Authorization: Bearer <access JWT>` (mobile); httpOnly cookie (web). Endpoints marked **U** need a user token, **A** an admin token, **–** are public |
| Language | `Accept-Language: en` or `ur`; the API returns `name`, `description`… in that language with English fallback |
| Pagination | `?page=1&size=20` → `{items, page, size, total}`; maximum size 100 |
| Errors | `{"error": {"code": "budget_not_found", "message": "...", "details": {...}}}` with the matching HTTP status (400, 401, 403, 404, 409, 413, 422, 429, 503) |
| Documentation | OpenAPI 3 generated by FastAPI at `/api/v1/docs`; source of the shared TypeScript types (NFR-09) |
| Rate limits | Redis counters: login 5/min per IP, AI Camera 10/min per user, chat 20/min per user; guests (TD-19) are counted per IP with the same limits |

### 4.7.2 Endpoint table

**Table 4.12: REST endpoints**

| # | Method | Path | Auth | Purpose | FR | UC (Ch3) |
|---|---|---|---|---|---|---|
| 1 | POST | `/auth/register` | – | Create account | FR-01-01 | UC-01 |
| 2 | POST | `/auth/login` | – | Get access + refresh tokens | FR-01-02 | UC-02 |
| 3 | POST | `/auth/refresh` | – (refresh token) | Rotate tokens | FR-01-02 | UC-02 |
| 4 | POST | `/auth/logout` | U | Revoke refresh token | FR-01-02 | UC-02 |
| 5 | POST | `/auth/password/forgot` | – | Email a reset link (same response whether or not the email exists) | FR-01-03 | UC-03 |
| 6 | POST | `/auth/password/reset` | – | Set a new password with the token | FR-01-03 | UC-03 |
| 7 | GET / PATCH / DELETE | `/users/me` | U | View / update profile, interests, language; delete the account (cascades to personal records, §4.9.3) | FR-01-04 | UC-04, UC-28 |
| 8 | GET | `/categories` | – | Interest categories | FR-02-02 | UC-06 |
| 9 | GET | `/destinations`, `/destinations/{id}` | – | Destinations and overview | FR-01-05, FR-02-03 | UC-05, UC-07 |
| 10 | GET | `/places?q=&category=&destination=&page=` | – | Search and filter places | FR-02-01, FR-02-02 | UC-06 |
| 11 | GET | `/places/{id}` | – | Place details, images, heritage summary, rating | FR-02-03, FR-10-03 | UC-07, UC-24 |
| 12 | GET | `/places/nearby?lat=&lon=&radius_km=&types=` | – | Nearby places and services (PostGIS) | FR-06-01, FR-06-02 | UC-16 |
| 13 | GET / PUT / DELETE | `/users/me/favorites[/{placeId}]` | U | List, add, remove favorites | FR-02-04 | UC-08 |
| 14 | GET | `/services?destination=&type=&max_price=` | – | Restaurants, activities, rentals, accommodation | FR-05-01..03 | UC-15 |
| 15 | GET | `/tour-packages?destination=&max_price=&days=` | – | Tour packages | FR-05-04 | UC-14 |
| 16 | POST | `/trips` | U | Create trip with budget and interests | FR-03-01, FR-04-02 | UC-09, UC-12 |
| 17 | GET | `/trips` | U | My Trips | FR-03-04 | UC-11 |
| 18 | GET / PATCH / DELETE | `/trips/{id}` | U (owner) | View, rename, delete trip | FR-03-04 | UC-11 |
| 19 | POST | `/trips/{id}/generate` | U (owner) | Generate the day-by-day itinerary | FR-03-02, FR-09-01 | UC-09, UC-21 |
| 20 | PUT | `/trips/{id}/itinerary` | U (owner) | Replace items after add/remove/reorder | FR-03-03 | UC-10 |
| 21 | GET | `/trips/{id}/route?day=` | U (owner) | Route geometry between the day's stops (OSRM) | FR-06-03 | UC-17, UC-10 |
| 22 | GET | `/route?from=lat,lon&to=lat,lon` | – | Route from the user to one place | FR-06-03 | UC-17 |
| 23 | GET | `/trips/{id}/estimate` | U (owner) | Category cost breakdown | FR-04-01 | UC-12 |
| 24 | PUT | `/trips/{id}/budget` | U (owner) | Set total and category allocations | FR-04-02 | UC-12 |
| 25 | GET / POST | `/trips/{id}/expenses` | U (owner) | List / add expenses; response includes `alert` when over threshold | FR-04-03 | UC-13 |
| 26 | PATCH / DELETE | `/expenses/{id}` | U (owner) | Edit / delete an expense | FR-04-03 | UC-13 |
| 27 | GET | `/budget-packages?destination=&budget=&days=&travellers=` | – | Budget-fitting package options | FR-04-04 | UC-14 |
| 28 | POST | `/recognition` | – / U | Recognize a landmark photo (`image`, `consent`) | FR-07-01..05 | UC-18 |
| 29 | POST | `/chat/messages` | – / U | Ask the chatbot; creates a session for logged-in users | FR-08-01..03 | UC-19 |
| 30 | GET / DELETE | `/chat/sessions`, `/chat/sessions/{id}` | U | Chat history; delete a session | FR-08-04 | UC-20 |
| 31 | GET | `/recommendations?destination=&limit=` | – / U | Personalized (U) or popular (guest) suggestions | FR-09-01, FR-09-02 | UC-21 |
| 32 | GET | `/videos?place=&destination=` | – | Guide videos | FR-10-01 | UC-22 |
| 33 | GET / POST | `/places/{id}/reviews`, `/services/{id}/reviews` | – / U | Read / write reviews | FR-10-02, FR-10-03 | UC-23, UC-24 |
| 34 | GET / POST / PATCH | `/bookings[/{id}]` | U | Booking records | FR-10-04 | UC-25 |
| 35 | GET | `/destinations/{id}/safety` | – | Safety and emergency info | FR-11-01 | UC-26 |
| 36 | GET | `/destinations/{id}/weather` | – | Current weather + 5-day forecast | FR-11-02 | UC-27 |
| 37 | POST | `/admin/login` → same as `/auth/login`, token must carry `role=admin` | – | Admin login | FR-12-01 | UC-29 |
| 38 | GET / POST / PATCH / DELETE | `/admin/{destinations,places,heritage,services,tour-packages,transport-fares,videos,safety}` | A | Content CRUD | FR-12-02..04 | UC-30, UC-31, UC-32 |
| 39 | POST | `/admin/heritage/{id}/verify`, `/admin/heritage/{id}/reject` | A | Verify (copies `pending_content` into the live columns) or reject with a reason; 403 if the caller submitted it (TD-20) | FR-12-02 | UC-30 |
| 40 | GET / PATCH | `/admin/reviews`, `/admin/users/{id}` | A | Moderate reviews; activate/block users | FR-12-05 | UC-33 |
| 41 | POST | `/admin/landmarks/{id}/images` | A | Upload reference images | FR-12-06 | UC-34 |
| 42 | POST | `/admin/knowledge-index/rebuild` | A | Rebuild the chatbot's FAISS index (runs in the background) | FR-12-06 | UC-34 |

**Language switching (FR-11-03)** needs no endpoint of its own: the client sends `Accept-Language`, stores the choice locally and, for a logged-in user, saves it with `PATCH /users/me`.

### 4.7.3 Example payloads

```
POST /api/v1/trips
{ "title": "Lahore weekend", "destinationId": 3, "originDestinationId": 1,
  "startDate": "2027-03-12", "durationDays": 2, "travellers": 2,
  "budgetPkr": 40000, "interestIds": [1, 4] }

201 Created
{ "id": "9b1e…", "status": "draft", "budget": { "totalPkr": 40000 }, … }

POST /api/v1/recognition   (multipart: image=<file>, consent=false)
200 OK
{ "recognized": true, "confidence": 0.93,
  "place": { "id": "5c2a…", "name": "Badshahi Mosque", "location": {"lat": 31.588, "lon": 74.310} },
  "heritage": { "builtPeriod": "1671–1673", "history": "…", "significance": "…",
                "keyFacts": ["…"], "sources": "…" } }

200 OK (not recognized)
{ "recognized": false, "tips": ["Hold the camera steady", "Include the whole building"] }
```

---

## 4.8 AI and Algorithm Design

### 4.8.1 Landmark recognition model (MOD-07)

| Item | Design |
|---|---|
| Task | Closed-set image classification over the supported landmark list: the proposed shortlist of **20 landmarks** in Table 4.12a (TD-21, awaiting team confirmation under OQ-02) |
| Model | Pre-trained **ViT-B/16** from Hugging Face, fine-tuned (TD-15). **EfficientNet-B0** is the fallback if inference on CPU is too slow for NFR-01 |
| Data | `LandmarkReferenceImage` rows: target ≥ 150 photos per landmark from the team's own photos and openly licensed sources, varied in angle, light, season and distance. Split 70 / 15 / 15 (train / validation / test), keeping near-duplicate photos in the same split |
| Augmentation | Random resized crop, horizontal flip (not for asymmetric buildings), colour jitter, slight rotation, blur |
| Training | Free GPU (Colab/Kaggle); AdamW, learning rate 2e-5 for the backbone and 1e-3 for the head, 10–15 epochs with early stopping on validation accuracy |
| Output | Top-3 labels with softmax probabilities |
| Acceptance target | ≥ 85 % top-1 accuracy on the test split; reported per landmark in the testing deliverable |
| Serving | Model loaded once at start-up of the `ai` container; inference on CPU is expected to take well under 1 s per image |

**Proposed landmark shortlist (TD-21).** The 20 landmarks below are spread over 10 destinations. They were chosen because they are well-known and often visited, visually distinctive, easy to photograph from public areas, covered by openly licensed photos for training, and documented in reliable sources (six of the sites are UNESCO World Heritage properties: Lahore Fort, Shalimar Gardens, Rohtas Fort, Taxila, Makli and Mohenjo-daro). The list stays **Proposed** until the team confirms it (OQ-02), ideally after the local-guide interview in Chapter 1 Appendix 1-B.

**Table 4.12a: Proposed AI Camera landmarks**

| # | Landmark | Destination | `model_label` | Note for the dataset |
|---|---|---|---|---|
| 1 | Badshahi Mosque | Lahore | `badshahi_mosque` | Confusion pair with 5 and 15 (Mughal mosques) |
| 2 | Lahore Fort | Lahore | `lahore_fort` | Photograph the Alamgiri Gate and the main façades |
| 3 | Minar-e-Pakistan | Lahore | `minar_e_pakistan` | – |
| 4 | Shalimar Gardens | Lahore | `shalimar_gardens` | Terraces and pavilions; varied seasons |
| 5 | Wazir Khan Mosque | Lahore | `wazir_khan_mosque` | Tile work; narrow streets limit angles |
| 6 | Tomb of Jahangir | Lahore | `jahangir_tomb` | – |
| 7 | Faisal Mosque | Islamabad | `faisal_mosque` | – |
| 8 | Pakistan Monument | Islamabad | `pakistan_monument` | – |
| 9 | Rohtas Fort | Jhelum | `rohtas_fort` | Gates (e.g. Sohail Gate) as main views |
| 10 | Dharmarajika Stupa | Taxila | `dharmarajika_stupa` | Ruins: include close and wide shots |
| 11 | Mazar-e-Quaid | Karachi | `mazar_e_quaid` | – |
| 12 | Frere Hall | Karachi | `frere_hall` | – |
| 13 | Mohatta Palace | Karachi | `mohatta_palace` | – |
| 14 | Makli Necropolis | Thatta | `makli_necropolis` | Large site: choose a few signature tombs |
| 15 | Shah Jahan Mosque | Thatta | `shah_jahan_mosque_thatta` | – |
| 16 | Tomb of Shah Rukn-e-Alam | Multan | `shah_rukn_e_alam_tomb` | – |
| 17 | Mahabat Khan Mosque | Peshawar | `mahabat_khan_mosque` | – |
| 18 | Baltit Fort | Hunza | `baltit_fort` | Confusion pair with 19 |
| 19 | Altit Fort | Hunza | `altit_fort` | Confusion pair with 18 |
| 20 | Mohenjo-daro | Larkana | `mohenjo_daro` | Large site: Great Bath and stupa mound as main views |

**Dataset size.** 20 landmarks × at least 150 photos = **at least 3,000 labelled photos**, split 70 / 15 / 15 into about 2,100 training, 450 validation and 450 test photos. A further **300 or more "other building" photos** (other mosques, forts and buildings not on the list) are used only to tune the thresholds below. The confusion pairs noted in the table are reported separately in the test results. If the team changes the list, the dataset size changes in proportion; the design does not.

**Decision rule (TD-06).** A photo of an unsupported building still produces *some* label, because a classifier must choose among known classes. To avoid confident wrong answers, the result is accepted only if **p₁ ≥ 0.70 and p₁ − p₂ ≥ 0.15**. The thresholds start at these values and are tuned on the validation set together with a small set of "other building" photos, choosing the point that keeps wrong acceptances below 5 %.

```
function recognize(image, user, consent):
    validate(image)                                  # type, ≤ 5 MB, decodable
    x      ← resize(image, 224) |> normalize
    probs  ← softmax(model(x))
    (l1,p1),(l2,p2) ← top2(probs)
    if p1 ≥ T_CONF and (p1 − p2) ≥ T_MARGIN:
        h ← HeritageInfo.find(model_label = l1, is_verified = true)
        if h exists:
            log(user, l1, p1, recognized = true, stored = consent)
            return Result(recognized = true, confidence = p1, place = h.place, heritage = h)
    log(user, l1, p1, recognized = false, stored = consent)
    return Result(recognized = false, tips = PHOTO_TIPS)
```

### 4.8.2 Chatbot RAG pipeline (MOD-08)

**Knowledge base.** The indexer turns every *published* place, *verified* heritage record, service, tour package and safety entry into short text chunks (≈ 300 tokens, English and Urdu versions separately), each tagged with its source table and ID. Chunks are embedded with a **multilingual sentence-embedding model** (e.g. `multilingual-e5-small`, TD-16), so an Urdu question can match English content and vice versa. Vectors are stored in a FAISS `IndexFlatIP` (cosine similarity on normalized vectors); with a few thousand chunks an exact index is fast enough. The admin's "Rebuild index" action (FR-12-06) re-runs the indexer and swaps the index atomically.

**Agent graph (LangGraph-style, TD-07).**

| Node | What it does |
|---|---|
| 1. Detect language & intent | Language from the script (Urdu/English); intent ∈ {place info, plan trip, budget, safety, weather, general} |
| 2. Retrieve | Embed the question; FAISS top-6; drop chunks below similarity 0.35; filter by destination if one is named |
| 3. Tools (optional) | `weather(destination)` → Open-Meteo; `estimate(destination, days, travellers)` → BudgetService; `recommend(...)` → Recommender (FR-08-03) |
| 4. Generate | Small open-source instruction model from Hugging Face (TD-16) with the system prompt below |
| 5. Ground check | Every place or landmark name in the answer must appear in the retrieved context; otherwise regenerate once, then fall back to a list of the retrieved items |
| 6. Respond | Answer + `sources` (table, id, title) so the client can link to the place page |

System prompt (summary): *"You are the Ghoomo Hamary Sang travel assistant. Answer only from the CONTEXT. If the context does not contain the answer, say you do not have verified information. Reply in the user's language (English or Urdu). Keep answers under 150 words. Never invent prices, dates or historical facts."*

Answers to identical questions are cached in Redis for one hour, and the generator limits output length, which keeps the first response within 8 s (NFR-01).

### 4.8.3 Recommendation, itinerary and budget algorithms (MOD-03, MOD-04, MOD-09)

**Scoring (content-based, TD-18).** Each candidate item *i* (place or activity) gets a score for user *u*:

```
score(u, i) = 0.45 · interest_match(u, i)          # 1 if i.category ∈ trip/user interests, else 0
            + 0.25 · normalized_rating(i)          # (avg_rating − 1) / 4, 0.5 if no reviews yet
            + 0.15 · popularity(i)                 # favorites + itinerary uses, min-max scaled
            + 0.15 · affordability(i, budget)      # 1 − cost_i / max_cost_per_stop, floored at 0
```

The weights are the starting values; they live in configuration, not code. Guests get the same formula without the interest term (FR-09-02). Each recommendation is returned with a short **reason** taken from its strongest term (for example "matches: history" or "highly rated"), as Chapter 2 FR-09-01 requires.

**Budget estimate (FR-04-01).**

```
transport     = 2 · avg(fare_min, fare_max)(origin → destination, cheapest mode) · travellers
accommodation = median accommodation price in destination · (days − 1) nights · ceil(travellers / 2) rooms
food          = destination.avg_food_cost_day_pkr · days · travellers
activities    = Σ cost of the selected stops · travellers
total         = transport + accommodation + food + activities
```

If no fare or accommodation data exists for a destination, that category is shown as "not available" instead of being guessed.

**Budget fitting and itinerary generation (FR-03-02, FR-04-04).**

```
function generateItinerary(trip):
    C        ← published places & activities in trip.destination, open on trip dates
    ranked   ← sort C by score(user, ·) descending
    fixed    ← transport + accommodation + food              # reserved first
    A        ← trip.budget − fixed                           # money left for paid stops
    if A < 0: return Plan(status = OVER_BUDGET, suggestions = cheaperOptions(trip))
    capacity ← trip.days · 8 h                               # 9:00–19:00 minus travel/meals
    selected ← []
    for i in ranked:                                         # greedy by score per rupee
        if cost(i) ≤ A and visit_time(i) ≤ capacity:
            selected.add(i); A −= cost(i); capacity −= visit_time(i)
    clusters ← kmeans(locations(selected), k = trip.days)    # one geographic cluster per day
    for each day d, cluster c:
        order ← nearestNeighbour(c, start = hotel or centre)
        schedule stops from 09:00 using visit_time + travel_time, respecting opening_hours
        move stops that do not fit to the next day with spare time
    save ItineraryItems, update Budget category estimates
    return Plan(status = OK)
```

Free places (entry fee 0) always fit the money constraint, so even a tight budget gets a full itinerary. `cheaperOptions` suggests a shorter stay, a cheaper transport mode or a matching `TourPackage`. **Budget packages (FR-04-04)** combine the cheapest, mid-range and comfort choices of accommodation and transport into three options and keep those whose total is within the budget.

**Edits (FR-03-03).** After the user drags or long-presses to reorder, the client sends the whole day list to `PUT /trips/{id}/itinerary`; the server recomputes start times and the activity estimate and returns updated totals.

---

## 4.9 Security Design

### 4.9.1 Authentication (FR-01-01..03, NFR-02, TD-05)

| Control | Design |
|---|---|
| Password storage | Argon2id (`argon2-cffi`, default parameters), minimum 8 characters with at least one letter and one digit |
| Access token | JWT signed with **RS256**, 15-minute lifetime; claims `sub`, `role`, `lang`, `exp`, `jti` |
| Refresh token | Opaque random 256-bit value inside a JWT with its `jti`; 7-day lifetime; hash stored in `refresh_token`; rotated on each use with reuse detection (§4.5.4) |
| Web storage | `access` and `refresh` in **httpOnly, Secure, SameSite=Lax** cookies; JavaScript cannot read them, which blocks token theft by XSS. State-changing requests also carry a CSRF token (double-submit cookie) |
| Mobile storage | **Expo SecureStore** (Android Keystore / iOS Keychain); tokens are never written to AsyncStorage |
| Password reset | Single-use token, 30 minutes, emailed; the response is identical whether or not the email is registered (no account enumeration); all refresh tokens revoked after reset |
| Brute force | 5 login attempts per minute per IP and per email (Redis), then HTTP 429 |

### 4.9.2 Authorization: role-based access control (FR-12-01)

**Table 4.13: Access matrix**

| Resource | Guest (ACT-1) | Registered User (ACT-2) | Admin (ACT-3) |
|---|---|---|---|
| Destinations, places, services, packages, videos, safety, weather, map | Read | Read | Read + manage |
| AI Camera, chatbot | Use (no history) | Use + history | Use |
| Recommendations | Popular items | Personalized | – |
| Profile, favorites, trips, budget, expenses, bookings | – | **Own records only** | – (no access to users' private trips) |
| Reviews | Read visible | Write own; read visible | Hide / restore all |
| Users | – | Own account | Activate/block |
| Heritage verification, reference images, knowledge index | – | – | Full |

Implementation: a FastAPI dependency `require_role("admin")` protects every `/admin` route, and every user-owned query filters by `user_id = current_user.id` in the repository, so changing an ID in the URL cannot expose another user's trip (returns 404). Heritage verification adds a four-eyes rule (TD-20): `AdminService.verifyHeritage` refuses with 403 when the caller is the record's `submitted_by`, and a database CHECK constraint enforces the same rule, so at least two admin accounts are needed to publish heritage content. The Admin console is also hidden in the mobile app (TD-04), but the server check is what enforces it.

### 4.9.3 Data protection and other controls

| Threat / concern | Control | Requirement |
|---|---|---|
| Eavesdropping | HTTPS only (TLS 1.2+), HSTS; database and Redis not exposed publicly | NFR-02 |
| SQL injection | SQLAlchemy parameterized queries only; no string-built SQL | NFR-02 |
| XSS | React escapes output by default; review text is stored as plain text and never rendered as HTML; Content-Security-Policy header | NFR-02 |
| Malicious uploads | Accept only JPEG/PNG/WebP up to 5 MB; decode with Pillow, re-encode, strip EXIF (removes GPS data); never execute or serve uploads from the API path | NFR-10 |
| Photo privacy | Photos processed in memory and discarded; stored only if the user ticks "help improve recognition" (consent), and then without EXIF (TD-17) | NFR-10 |
| Personal data | Only name, email, age and interests collected; no data sold or shared; user can delete the account, which cascades to trips, expenses, favorites, chats | NFR-10 |
| Prompt injection in chat | The model has no tool that writes data; context comes only from verified records; user text is placed in a delimited section of the prompt | NFR-05 |
| Abuse / cost | Rate limits on AI endpoints; request size limits in Nginx | NFR-06, NFR-11 |
| Secrets | Environment variables, `.env` excluded from Git; RS256 private key only on the API container | NFR-02 |
| Availability | Health checks and `restart: unless-stopped`; if the AI service or an external API is down, the API returns 503 with a friendly message and the rest of the app keeps working | NFR-06 |
| Auditing | Admin create/update/delete actions logged with admin ID and timestamp (application log) | NFR-05 |

---

## 4.10 User Interface Design

### 4.10.1 UI principles

| Principle | Web Application | Mobile Application |
|---|---|---|
| Layout | Responsive grid (Tailwind breakpoints); planning screens use a two-pane layout (list + map) on wide screens | Single column; bottom tab bar; thumb-reachable primary buttons (NFR-03) |
| Language | EN/UR toggle in the header; `dir="rtl"` on `<html>` for Urdu; Noto Nastaliq Urdu font | EN/UR in Settings and on first launch; `I18nManager.forceRTL` for Urdu; same font |
| Shared look | Colours, spacing and type scale from `packages/ui-tokens` | Same tokens |
| Accessibility | WCAG 2.1 AA contrast; keyboard navigation; alt text on images | Minimum 44 × 44 pt touch targets; screen-reader labels; dynamic font size |
| Feedback | Skeleton loaders; toasts; inline form errors | Same, plus haptic feedback on capture and on the overspend alert |
| Offline (mobile) | – | Saved trips and safety numbers cached on the device so they are visible without signal |

### 4.10.2 Web site map

![Figure 4.11: Web application site map, including the Admin console](../diagrams/rendered/ch4-web-sitemap.png)

### 4.10.3 Mobile navigation map

![Figure 4.12: Mobile application navigation map](../diagrams/rendered/ch4-mobile-navigation.png)

The AI Camera sits in the centre of the tab bar because it is the feature used most on-site (platform matrix, MOD-07).

### 4.10.4 Low-fidelity wireframes

The wireframes show layout and content only; colours and final visuals come later in development.

**W-1 Web: Home page (FR-02-01, FR-09-02, FR-11-03)**

```
+----------------------------------------------------------------------------+
| [Logo] Ghoomo Hamary Sang   Destinations  Map  AI Camera  Chat   EN|UR [Login]|
+----------------------------------------------------------------------------+
|                  Plan your trip. Know every landmark.                      |
|        [ Search places, cities, food ...                  ] [Search]       |
|        [ Plan a new trip ]   [ Identify a landmark ]                       |
+----------------------------------------------------------------------------+
| Recommended for you                                              See all > |
| +----------+ +----------+ +----------+ +----------+                        |
| | [image]  | | [image]  | | [image]  | | [image]  |                        |
| | Name     | | Name     | | Name     | | Name     |                        |
| | ★4.6 Rs0 | | ★4.2 Rs50| | ★4.8 Rs.. | | ★4.1 ... |                        |
| +----------+ +----------+ +----------+ +----------+                        |
| Popular destinations                 | Weather: Lahore 24°C ☀  | Safety >   |
+----------------------------------------------------------------------------+
```

**W-2 Web: Trip detail with itinerary and map (FR-03-02, FR-03-03, FR-06-03, FR-04-01)**

```
+----------------------------------------------------------------------------+
| < My Trips   Lahore weekend · 12–13 Mar · 2 travellers      [Edit] [Delete]|
+-------------------------------+--------------------------------------------+
| [Day 1] [Day 2]               |                                            |
| 09:00 ≡ Badshahi Mosque  Rs 0 |            [ interactive map ]             |
| 10:30 ≡ Lahore Fort    Rs 1000|        1 ●──────● 2                        |
| 13:00 ≡ Lunch: Food St. Rs 2k |                  \                         |
| 15:00 ≡ Shalimar Gardens Rs 50|                   ● 3 ── ● 4               |
| [+ Add stop]   (drag ≡ to reorder)                                         |
+-------------------------------+--------------------------------------------+
| Budget: Rs 40,000   Estimated: Rs 36,400   [■■■■■■■■■□] 91%  [Budget >]    |
| Transport 8,000 · Stay 12,000 · Food 9,600 · Activities 6,800              |
+----------------------------------------------------------------------------+
```

**W-3 Web: AI Camera result (FR-07-01..05)**

```
+----------------------------------------------------------------------------+
| AI Camera                                                                  |
| +---------------------------+   Badshahi Mosque            Confidence 93% |
| |                           |   Lahore, Punjab · 1671–1673 (Mughal era)    |
| |   [uploaded photo]        |   History: ......................          |
| |                           |   Significance: .................          |
| +---------------------------+   Key facts: • ...  • ...                  |
| [Upload image] [Use webcam]     Sources: ...                              |
| [ ] Help improve recognition     [Open place page]  [Show on map]          |
+----------------------------------------------------------------------------+
```

**W-4 Web: Admin console, heritage verification (FR-12-02, FR-12-06)**

```
+-------------+--------------------------------------------------------------+
| ADMIN       | Heritage records                       [+ New]  [Rebuild index]|
| Dashboard   | Search [..........]  Status [Unverified ▼]                   |
| Destinations| +--------------------+-----------+----------+-------+-------+ |
| Places      | | Landmark           | Label     | Images   | Status| Action| |
| Heritage  < | | Badshahi Mosque    | badshahi_ | 182      | ✔     | Edit  | |
| Services    | | Lahore Fort        | lahore_fo | 164      | ✖     |Verify | |
| Packages    | | Faisal Mosque      | faisal_mo | 97 (low) | ✖     | Edit  | |
| Reviews     | +--------------------+-----------+----------+-------+-------+ |
| Users       |                                     < 1 2 3 >                |
+-------------+--------------------------------------------------------------+
```

**M-1 Mobile: Home (FR-09-02, FR-11-01, FR-11-02)**

```
+------------------------+
| Salaam!          EN|UR |
| [ Search ...        🔍]|
| Lahore 24°C ☀  Safety >|
| For you                |
| [img][img][img] →      |
| Quick actions          |
| [Plan trip][Chat][SOS] |
| Your next trip         |
| Lahore weekend · 12 Mar|
+------------------------+
| ⌂  🔍  (📷)  🧳  👤    |
+------------------------+
```

**M-2 Mobile: AI Camera and result card (FR-07-01..05)**

```
+------------------------+     +------------------------+
|  ✕            ⚡ flash |     | [photo thumbnail]      |
|                        |     | Badshahi Mosque   93%  |
|   [ camera preview ]   |     | Lahore · 1671–1673     |
|    ┌──────────────┐    |     | History ............   |
|    │ frame the    │    |     | Significance .......   |
|    │ landmark     │    |     | Key facts • ... • ...  |
|    └──────────────┘    |     | [Open place] [Map]     |
| [Gallery]  ( ◉ )       |     | [Try another photo]    |
+------------------------+     +------------------------+
```

**M-3 Mobile: Trip detail with day tabs (FR-03-02, FR-03-03, FR-06-03)**

```
+------------------------+
| < Lahore weekend    ⋮  |
| [Day 1] [Day 2]        |
| [   route map      ]   |
| 09:00 Badshahi Mosque  |
| 10:30 Lahore Fort      |
| 13:00 Food Street      |
| (long-press to reorder)|
| Budget 91% [■■■■■■■■□] |
| [ + Add expense ]      |
+------------------------+
```

**M-4 Mobile: Budget and add-expense sheet (FR-04-02, FR-04-03)**

```
+------------------------+
| < Budget               |
| Rs 36,400 of 40,000    |
| [■■■■■■■■■□] 91%       |
| ⚠ You have used 91% of |
|   your budget          |
| Transport  ■■■■□ 8,000 |
| Stay       ■■■■■ 12,000|
| Food       ■■■□□ 9,600 |
| Activities ■■□□□ 6,800 |
| +--------------------+ |
| | Add expense        | |
| | Amount [ Rs ____ ] | |
| | Category [Food ▼]  | |
| | [ Save ]           | |
| +--------------------+ |
+------------------------+
```

---

## 4.11 Requirements Traceability (Design)

**Table 4.14: Modules → design elements**

| Module | Use cases (Ch3) | Main classes / tables | Endpoints (Table 4.12) | Screens (web / mobile) | NFRs addressed |
|---|---|---|---|---|---|
| MOD-01 | UC-01..05 | `User`, `RefreshToken`, `PasswordResetToken`, `UserInterest` · `AuthService` | 1–7 | /login, /register, /profile · Auth stack, Profile | NFR-02, NFR-04 |
| MOD-02 | UC-06..08 | `Destination`, `Place`, `PlaceImage`, `Category`, `Favorite` · `PlaceService` | 8–13 | /places, /places/:id · Explore, Place detail | NFR-01, NFR-03 |
| MOD-03 | UC-09..11 | `Trip`, `TripInterest`, `ItineraryItem` · `TripService`, `ItineraryPlanner` | 16–21 | W-2 · M-3 | NFR-01, NFR-03 |
| MOD-04 | UC-12..14 | `Budget`, `Expense`, `TransportFare` · `BudgetService` | 23–27 | /trips/:id/budget · M-4 | NFR-01 |
| MOD-05 | UC-14, UC-15 | `Service`, `TourPackage` | 14, 15 | /services · Services list | NFR-03 |
| MOD-06 | UC-16, UC-17 | PostGIS queries · `RoutingClient` | 12, 21, 22 | /map · Nearby map | NFR-01, NFR-11 |
| MOD-07 | UC-18 | `HeritageInfo`, `LandmarkReferenceImage`, `RecognitionLog` · `RecognitionService`, `LandmarkClassifier` | 28 | W-3 · M-2 | NFR-01, NFR-05, NFR-10 |
| MOD-08 | UC-19, UC-20 | `ChatSession`, `ChatMessage` · `ChatService`, `ChatbotAgent`, `Retriever` | 29, 30 | /chat · Chat screen | NFR-01, NFR-04, NFR-05 |
| MOD-09 | UC-21 | `Recommender` | 19, 31 | W-1 · M-1 | NFR-01 |
| MOD-10 | UC-22..25 | `GuideVideo`, `Review`, `BookingRecord` | 32–34 | Place page, /bookings · Place detail, My Bookings | NFR-03 |
| MOD-11 | UC-26..28 | `SafetyInfo` · `WeatherClient` · i18n | 35, 36, `Accept-Language` | /safety, header toggle · Safety, Settings | NFR-04, NFR-06 |
| MOD-12 | UC-29..34 | All content tables · `AdminService` | 37–42 | W-4 (Admin console only) | NFR-02, NFR-05 |

**Table 4.15: NFR → design decisions**

| NFR | Design decision (section) |
|---|---|
| NFR-01 Performance | Redis cache, GiST/trigram indexes, AI in a separate service, client-side image resize, chat answer cache (§4.3, §4.6.4, §4.8) |
| NFR-02 Security | Argon2id, RS256 JWT + refresh rotation, RBAC, HTTPS, CSRF, rate limits (§4.9) |
| NFR-03 Usability | Wizard flows, two-pane web planner, bottom tabs on mobile, wireframes W-1..4 / M-1..4 (§4.10) |
| NFR-04 Localization | `_en`/`_ur` columns, `Accept-Language`, RTL layout on both clients, multilingual embeddings (§4.6, §4.7, §4.8.2, §4.10) |
| NFR-05 Reliability of information | `is_verified` gate for heritage, RAG grounding check, confidence + margin threshold (§4.5.1, §4.8) |
| NFR-06 Availability | Health checks, restart policy, graceful 503s, cached weather/routes (§4.3, §4.9.3) |
| NFR-07 Scalability | Stateless API replicas, Redis, internal AI service that can move to its own machine (§4.1, §4.3) |
| NFR-08 Compatibility | Next.js for modern browsers; Expo targets Android 10+ / iOS 15+ (§4.3) |
| NFR-09 Maintainability | Monorepo, layered API, OpenAPI-generated shared types and client (§4.2, §4.7) |
| NFR-10 Privacy | In-memory photo processing, consent flag, EXIF stripping, account deletion cascade (§4.9.3) |
| NFR-11 Cost | Open-source models and libraries, OSM/OSRM/Open-Meteo, one VM (§4.3, TD-13) |

---

## 4.12 Summary

This chapter designed the complete system for both platforms. A **layered client–server architecture** connects the Next.js web application, the web-only Admin console and the Expo mobile application to one **stateless FastAPI backend**, with AI work isolated in an internal service. The **monorepo** (now accepted, TD-03) shares types and the API client between the two clients. The **class design** defines 26 entities and the service classes that implement them. Four **design sequence diagrams** detail the AI Camera, the RAG chatbot, itinerary-and-budget generation and token refresh. The **database** design (ERD, data dictionary and `schema.sql`) finalizes the entity names in the registry. **42 REST endpoints** cover all 48 functional requirements. The **AI design** specifies the recognition model and its confidence rule, the grounded RAG pipeline and the budget-constrained itinerary algorithm. The **security design** covers authentication, RBAC and data protection. The **UI design** provides a web site map, a mobile navigation map and eight low-fidelity wireframes.

**Open items:** the landmark shortlist (Table 4.12a, TD-21) awaits team confirmation (OQ-02). The supervisor approved the weather and routing services (TD-13, OQ-04), and reviews are post-moderated (TD-22, OQ-08). Tables 4.12 and 4.14 now trace every endpoint and module to the Chapter 3 use cases (UC-01..UC-34).
