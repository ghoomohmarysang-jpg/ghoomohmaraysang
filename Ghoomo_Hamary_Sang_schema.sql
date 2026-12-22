-- =====================================================================
-- Ghoomo Hamary Sang: PostgreSQL 16 + PostGIS schema (Chapter 4, Section 4.6)
-- One database shared by the web application, the mobile application
-- and the Admin console: 26 tables, 13 enumerated types and 2 views.
-- Table names are singular snake_case (User -> app_user, because "user" is
-- a reserved word in PostgreSQL). Bilingual content uses paired *_en / *_ur
-- columns. Money is stored in Pakistani rupees as NUMERIC(10,2).
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;   -- gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS pg_trgm;    -- fuzzy keyword search (FR-02-01)

-- ---------- enumerated types ----------
CREATE TYPE user_role        AS ENUM ('user', 'admin');
CREATE TYPE app_language     AS ENUM ('en', 'ur');
CREATE TYPE service_type     AS ENUM ('restaurant', 'cafe', 'activity', 'rental', 'accommodation');
CREATE TYPE transport_mode   AS ENUM ('bus', 'train', 'air', 'car');
CREATE TYPE trip_status      AS ENUM ('draft', 'planned', 'ongoing', 'completed');
CREATE TYPE expense_category AS ENUM ('transport', 'accommodation', 'food', 'activities');
CREATE TYPE booking_type     AS ENUM ('accommodation', 'rental', 'tour_package', 'activity', 'other');
CREATE TYPE booking_status   AS ENUM ('planned', 'confirmed', 'cancelled');
CREATE TYPE review_status    AS ENUM ('visible', 'hidden');   -- shown at once, an admin can hide it
CREATE TYPE safety_type      AS ENUM ('helpline', 'police', 'hospital', 'rescue', 'tourist_police', 'advisory');
CREATE TYPE chat_sender      AS ENUM ('user', 'assistant');
CREATE TYPE image_split      AS ENUM ('train', 'validation', 'test');
CREATE TYPE heritage_status  AS ENUM ('draft', 'pending_verification', 'verified', 'archived');  -- Section 3.8.3

-- ---------- MOD-01 Account & Profile ----------
CREATE TABLE app_user (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name          VARCHAR(100) NOT NULL,
    email              VARCHAR(255) NOT NULL UNIQUE,
    password_hash      VARCHAR(255) NOT NULL,                -- argon2id (NFR-02)
    age                SMALLINT CHECK (age BETWEEN 10 AND 120),
    preferred_language app_language NOT NULL DEFAULT 'en',
    role               user_role    NOT NULL DEFAULT 'user',
    is_active          BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at         TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at         TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE refresh_token (
    jti         UUID PRIMARY KEY,
    user_id     UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    token_hash  VARCHAR(128) NOT NULL,                        -- SHA-256 of the token
    client      VARCHAR(10)  NOT NULL CHECK (client IN ('web', 'mobile')),
    expires_at  TIMESTAMPTZ  NOT NULL,
    revoked_at  TIMESTAMPTZ,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX ix_refresh_token_user ON refresh_token(user_id);

CREATE TABLE password_reset_token (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    token_hash  VARCHAR(128) NOT NULL,
    expires_at  TIMESTAMPTZ  NOT NULL,                        -- 30 minutes
    used_at     TIMESTAMPTZ
);

CREATE TABLE category (
    id       SERIAL PRIMARY KEY,
    slug     VARCHAR(50)  NOT NULL UNIQUE,                    -- e.g. heritage, nature, food, adventure
    name_en  VARCHAR(80)  NOT NULL,
    name_ur  VARCHAR(80)  NOT NULL,
    icon     VARCHAR(50)
);

CREATE TABLE user_interest (
    user_id     UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    category_id INT  NOT NULL REFERENCES category(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, category_id)
);

-- ---------- MOD-02 Destinations & Places ----------
CREATE TABLE destination (
    id                   SERIAL PRIMARY KEY,
    name_en              VARCHAR(100) NOT NULL UNIQUE,
    name_ur              VARCHAR(100) NOT NULL,
    province             VARCHAR(60)  NOT NULL,
    description_en       TEXT,
    description_ur       TEXT,
    location             GEOGRAPHY(Point, 4326) NOT NULL,
    avg_food_cost_day_pkr NUMERIC(10,2),                      -- used by the budget estimate (FR-04-01)
    is_published         BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE place (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    destination_id     INT  NOT NULL REFERENCES destination(id) ON DELETE RESTRICT,
    category_id        INT  NOT NULL REFERENCES category(id) ON DELETE RESTRICT,
    name_en            VARCHAR(150) NOT NULL,
    name_ur            VARCHAR(150) NOT NULL,
    description_en     TEXT NOT NULL,
    description_ur     TEXT,
    address            VARCHAR(255),
    location           GEOGRAPHY(Point, 4326) NOT NULL,
    opening_hours      VARCHAR(120),                          -- e.g. "Mo-Su 08:00-18:00" (OSM syntax)
    entry_fee_pkr      NUMERIC(10,2) NOT NULL DEFAULT 0,
    avg_visit_minutes  SMALLINT NOT NULL DEFAULT 60,
    is_published       BOOLEAN  NOT NULL DEFAULT FALSE,
    created_by         UUID REFERENCES app_user(id) ON DELETE SET NULL,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_place_location ON place USING GIST (location);
CREATE INDEX ix_place_dest_cat ON place(destination_id, category_id);
CREATE INDEX ix_place_name_en_trgm ON place USING GIN (name_en gin_trgm_ops);
CREATE INDEX ix_place_name_ur_trgm ON place USING GIN (name_ur gin_trgm_ops);

CREATE TABLE place_image (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    place_id   UUID NOT NULL REFERENCES place(id) ON DELETE CASCADE,
    url        VARCHAR(500) NOT NULL,
    caption    VARCHAR(200),
    credit     VARCHAR(200),                                  -- license / photographer
    sort_order SMALLINT NOT NULL DEFAULT 0
);

CREATE TABLE favorite (
    user_id    UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    place_id   UUID NOT NULL REFERENCES place(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, place_id)
);

-- ---------- MOD-07 AI Camera (heritage) ----------
CREATE TABLE heritage_info (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    place_id         UUID NOT NULL UNIQUE REFERENCES place(id) ON DELETE CASCADE,
    model_label      VARCHAR(80) NOT NULL UNIQUE,             -- class name output by the recognition model
    built_period     VARCHAR(100),
    history_en       TEXT NOT NULL,
    history_ur       TEXT,
    significance_en  TEXT NOT NULL,
    significance_ur  TEXT,
    key_facts        JSONB NOT NULL DEFAULT '[]',             -- [{"en": "...", "ur": "..."}]
    sources          TEXT NOT NULL,                           -- references used for verification
    submitted_by     UUID REFERENCES app_user(id) ON DELETE SET NULL,  -- admin who last submitted the content
    status           heritage_status NOT NULL DEFAULT 'draft',   -- workflow state (Section 3.8.3)
    pending_content  JSONB,                                   -- edit awaiting verification; live columns keep the last verified version
    rejection_reason VARCHAR(300),                            -- set when a second admin rejects (back to draft)
    is_verified      BOOLEAN NOT NULL DEFAULT FALSE,          -- a verified version is live; only these rows are shown (NFR-05)
    verified_by      UUID REFERENCES app_user(id) ON DELETE SET NULL,
    verified_at      TIMESTAMPTZ,
    -- four-eyes check: a second admin must verify
    CONSTRAINT heritage_verifier_differs CHECK (verified_by IS NULL OR submitted_by IS NULL OR verified_by <> submitted_by),
    -- the Urdu text is required before a record can be verified (NFR-04)
    CONSTRAINT heritage_urdu_when_verified CHECK (NOT is_verified OR (history_ur IS NOT NULL AND significance_ur IS NOT NULL)),
    -- an archived record is never shown to users
    CONSTRAINT heritage_archived_hidden CHECK (status <> 'archived' OR NOT is_verified)
);

CREATE TABLE landmark_reference_image (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    heritage_info_id UUID NOT NULL REFERENCES heritage_info(id) ON DELETE CASCADE,
    file_path        VARCHAR(500) NOT NULL,
    split            image_split NOT NULL DEFAULT 'train',
    license          VARCHAR(100) NOT NULL,
    uploaded_by      UUID REFERENCES app_user(id) ON DELETE SET NULL,
    uploaded_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE recognition_log (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,   -- nothing is logged for a guest (FR-01-05)
    place_id         UUID REFERENCES place(id) ON DELETE SET NULL,
    predicted_label  VARCHAR(80),
    confidence       NUMERIC(4,3) CHECK (confidence BETWEEN 0 AND 1),
    recognized       BOOLEAN NOT NULL,
    client           VARCHAR(10) NOT NULL CHECK (client IN ('web', 'mobile')),
    image_stored     BOOLEAN NOT NULL DEFAULT FALSE,                    -- only with consent (NFR-10)
    image_path       VARCHAR(500),
    latency_ms       INT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (image_stored OR image_path IS NULL)
);

-- ---------- MOD-05 Restaurants, Activities, Rentals & Packages ----------
CREATE TABLE service (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    destination_id  INT NOT NULL REFERENCES destination(id) ON DELETE RESTRICT,
    type            service_type NOT NULL,
    name_en         VARCHAR(150) NOT NULL,
    name_ur         VARCHAR(150),
    description_en  TEXT,
    description_ur  TEXT,
    location        GEOGRAPHY(Point, 4326),
    address         VARCHAR(255),
    phone           VARCHAR(30),
    price_min_pkr   NUMERIC(10,2),
    price_max_pkr   NUMERIC(10,2),
    price_unit      VARCHAR(30),                              -- per person / per night / per day
    attributes      JSONB NOT NULL DEFAULT '{}',              -- cuisine, vehicle type, seats ...
    is_published    BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (price_max_pkr IS NULL OR price_min_pkr IS NULL OR price_max_pkr >= price_min_pkr)
);
CREATE INDEX ix_service_location ON service USING GIST (location);
CREATE INDEX ix_service_dest_type ON service(destination_id, type);

CREATE TABLE tour_package (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    destination_id  INT NOT NULL REFERENCES destination(id) ON DELETE RESTRICT,
    title_en        VARCHAR(150) NOT NULL,
    title_ur        VARCHAR(150),
    operator_name   VARCHAR(150),
    duration_days   SMALLINT NOT NULL CHECK (duration_days > 0),
    price_pkr       NUMERIC(10,2) NOT NULL,
    inclusions_en   TEXT,
    inclusions_ur   TEXT,
    contact         VARCHAR(100),
    is_published    BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE transport_fare (
    id                   SERIAL PRIMARY KEY,
    from_destination_id  INT NOT NULL REFERENCES destination(id) ON DELETE CASCADE,
    to_destination_id    INT NOT NULL REFERENCES destination(id) ON DELETE CASCADE,
    mode                 transport_mode NOT NULL,
    fare_min_pkr         NUMERIC(10,2) NOT NULL,
    fare_max_pkr         NUMERIC(10,2) NOT NULL,
    duration_hours       NUMERIC(4,1),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (from_destination_id, to_destination_id, mode)
);

-- ---------- MOD-03 Trip Planner / MOD-04 Budget ----------
CREATE TABLE trip (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id              UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    destination_id       INT  NOT NULL REFERENCES destination(id) ON DELETE RESTRICT,
    origin_destination_id INT REFERENCES destination(id) ON DELETE SET NULL,
    title                VARCHAR(150) NOT NULL,
    start_date           DATE NOT NULL,
    duration_days        SMALLINT NOT NULL CHECK (duration_days BETWEEN 1 AND 30),
    travelers            SMALLINT NOT NULL DEFAULT 1 CHECK (travelers BETWEEN 1 AND 20),
    status               trip_status NOT NULL DEFAULT 'draft',
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_trip_user ON trip(user_id);

CREATE TABLE trip_interest (
    trip_id     UUID NOT NULL REFERENCES trip(id) ON DELETE CASCADE,
    category_id INT  NOT NULL REFERENCES category(id) ON DELETE CASCADE,
    PRIMARY KEY (trip_id, category_id)
);

CREATE TABLE itinerary_item (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id            UUID NOT NULL REFERENCES trip(id) ON DELETE CASCADE,
    day_number         SMALLINT NOT NULL CHECK (day_number >= 1),
    position           SMALLINT NOT NULL CHECK (position >= 1),
    place_id           UUID REFERENCES place(id) ON DELETE SET NULL,
    service_id         UUID REFERENCES service(id) ON DELETE SET NULL,
    custom_title       VARCHAR(150),                          -- user-added stop with no catalog entry
    start_time         TIME,
    duration_minutes   SMALLINT,
    estimated_cost_pkr NUMERIC(10,2) NOT NULL DEFAULT 0,
    note               VARCHAR(300),
    UNIQUE (trip_id, day_number, position),
    CHECK (place_id IS NOT NULL OR service_id IS NOT NULL OR custom_title IS NOT NULL)
);

CREATE TABLE budget (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id             UUID NOT NULL UNIQUE REFERENCES trip(id) ON DELETE CASCADE,
    total_pkr           NUMERIC(10,2) NOT NULL CHECK (total_pkr >= 0),
    -- estimate per category (FR-04-01); NULL means "not available"
    transport_est_pkr       NUMERIC(10,2) CHECK (transport_est_pkr >= 0),
    accommodation_est_pkr   NUMERIC(10,2) CHECK (accommodation_est_pkr >= 0),
    food_est_pkr            NUMERIC(10,2) CHECK (food_est_pkr >= 0),
    activities_est_pkr      NUMERIC(10,2) CHECK (activities_est_pkr >= 0),
    -- optional limit per category set by the user (FR-04-02)
    transport_limit_pkr     NUMERIC(10,2) CHECK (transport_limit_pkr >= 0),
    accommodation_limit_pkr NUMERIC(10,2) CHECK (accommodation_limit_pkr >= 0),
    food_limit_pkr          NUMERIC(10,2) CHECK (food_limit_pkr >= 0),
    activities_limit_pkr    NUMERIC(10,2) CHECK (activities_limit_pkr >= 0),
    alert_threshold     NUMERIC(3,2)  NOT NULL DEFAULT 0.90 CHECK (alert_threshold BETWEEN 0.5 AND 1.0)
);

CREATE TABLE expense (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    budget_id   UUID NOT NULL REFERENCES budget(id) ON DELETE CASCADE,
    category    expense_category NOT NULL,
    amount_pkr  NUMERIC(10,2) NOT NULL CHECK (amount_pkr > 0),
    spent_on    DATE NOT NULL,
    note        VARCHAR(200),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_expense_budget ON expense(budget_id);

-- ---------- MOD-10 Videos, Reviews & Booking Records ----------
CREATE TABLE guide_video (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    place_id        UUID REFERENCES place(id) ON DELETE CASCADE,
    destination_id  INT  REFERENCES destination(id) ON DELETE CASCADE,
    title           VARCHAR(150) NOT NULL,
    url             VARCHAR(500) NOT NULL,                    -- hosted file or embeddable link
    language        app_language NOT NULL DEFAULT 'en',
    duration_sec    INT,
    is_published    BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (place_id IS NOT NULL OR destination_id IS NOT NULL)
);

CREATE TABLE review (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    place_id    UUID REFERENCES place(id) ON DELETE CASCADE,
    service_id  UUID REFERENCES service(id) ON DELETE CASCADE,
    rating      SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     VARCHAR(1000),
    status      review_status NOT NULL DEFAULT 'visible',     -- shown at once; an admin can hide it (FR-12-05)
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK ((place_id IS NULL) <> (service_id IS NULL))         -- exactly one target
);
CREATE UNIQUE INDEX ux_review_user_place   ON review(user_id, place_id)   WHERE place_id IS NOT NULL;
CREATE UNIQUE INDEX ux_review_user_service ON review(user_id, service_id) WHERE service_id IS NOT NULL;

CREATE TABLE booking_record (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    trip_id          UUID REFERENCES trip(id) ON DELETE SET NULL,
    type             booking_type NOT NULL,
    service_id       UUID REFERENCES service(id) ON DELETE SET NULL,
    tour_package_id  UUID REFERENCES tour_package(id) ON DELETE SET NULL,
    title            VARCHAR(150) NOT NULL,
    booking_date     DATE NOT NULL,
    number_of_people SMALLINT NOT NULL DEFAULT 1 CHECK (number_of_people BETWEEN 1 AND 20),
    reference        VARCHAR(80),                             -- e.g. hotel confirmation number (no payment)
    amount_pkr       NUMERIC(10,2),
    status           booking_status NOT NULL DEFAULT 'planned',   -- 'completed' is derived: booking_date < current_date and status <> 'cancelled' (Section 3.8.2)
    notes            VARCHAR(300),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ---------- MOD-11 Safety, Emergency, Weather ----------
CREATE TABLE safety_info (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    destination_id  INT REFERENCES destination(id) ON DELETE CASCADE,   -- NULL = national
    type            safety_type NOT NULL,
    name_en         VARCHAR(150) NOT NULL,
    name_ur         VARCHAR(150),
    phone           VARCHAR(30),
    address         VARCHAR(255),
    location        GEOGRAPHY(Point, 4326),
    details_en      TEXT,
    details_ur      TEXT,
    is_published    BOOLEAN NOT NULL DEFAULT FALSE
);
-- Weather is fetched live from Open-Meteo and cached in Redis; it is not stored here.

-- ---------- MOD-08 AI Chatbot ----------
CREATE TABLE chat_session (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
    title       VARCHAR(150),
    language    app_language NOT NULL DEFAULT 'en',
    started_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE chat_message (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id  UUID NOT NULL REFERENCES chat_session(id) ON DELETE CASCADE,
    sender      chat_sender NOT NULL,
    content     TEXT NOT NULL,
    source_refs JSONB NOT NULL DEFAULT '[]',                  -- [{"type": "place", "id": "..."}]
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_chat_message_session ON chat_message(session_id, created_at);

-- ---------- Helper views: average rating per place and per service (FR-10-03) ----------
CREATE VIEW place_rating AS
SELECT place_id, ROUND(AVG(rating)::numeric, 1) AS avg_rating, COUNT(*) AS review_count
FROM review
WHERE status = 'visible' AND place_id IS NOT NULL
GROUP BY place_id;

CREATE VIEW service_rating AS
SELECT service_id, ROUND(AVG(rating)::numeric, 1) AS avg_rating, COUNT(*) AS review_count
FROM review
WHERE status = 'visible' AND service_id IS NOT NULL
GROUP BY service_id;
