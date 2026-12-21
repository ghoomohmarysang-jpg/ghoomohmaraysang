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
| `AdminService` | api | Admin CRUD, verification, moderation, index rebuild |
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

Weather is not stored; it is fetched live and cached in Redis for 30 minutes (TD-13). The view `place_rating` computes average ratings from approved reviews (FR-10-03).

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
| heritage_info.is_verified / verified_by / verified_at | BOOLEAN / UUID / TIMESTAMPTZ | verified NN | Only verified rows are ever returned (NFR-05) |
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
| review.status | review_status | NN, default `pending` | Admin moderation (FR-12-05) |
| booking_record.user_id / trip_id | UUID | user NN | Owner and optional trip |
| booking_record.type / service_id / tour_package_id / title | – | type, title NN | What was booked (record only, no payment) |
| booking_record.booking_date / reference / amount_pkr / status / notes | – | date NN | Reservation details (FR-10-04) |
| guide_video.place_id / destination_id | – | at least one not null | What the video is about |
| guide_video.title / url / language / duration_sec / is_published | – | title, url NN | Video metadata (FR-10-01) |
| safety_info.destination_id | INT | nullable (NULL = national) | Scope |
| safety_info.type | safety_type | NN | helpline, police, hospital, rescue, tourist_police, advisory |
| safety_info.name_en/ur, phone, address, location, details_en/ur | – | name_en NN | Contact details (FR-11-01) |
| chat_session.user_id / title / language / started_at | – | user NN | Conversation (FR-08-04) |
| chat_message.session_id / sender / content / source_refs / created_at | – | NN | One message; `source_refs` lists the records the answer used |

### 4.6.4 SQL schema

The full DDL is in [`schema.sql`](schema.sql) (26 tables, 12 enumerated types, 1 view). It includes the indexes that matter for performance (NFR-01):

- **GiST** indexes on `place.location` and `service.location` for "nearby" queries such as `ST_DWithin(location, ST_MakePoint(:lon, :lat)::geography, :radius_m)`;
- a **trigram GIN** index on `place.name_en` for typo-tolerant keyword search;
- composite indexes on `(destination_id, category_id)` and `(destination_id, type)` for the filter panels;
- **CHECK** constraints that enforce business rules in the database (rating 1–5, positive expenses, exactly one review target, photo path only when consent was given).

Migrations are managed with **Alembic**; `schema.sql` is the reviewed baseline that the first migration reproduces.

---

