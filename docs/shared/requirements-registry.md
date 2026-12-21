# Requirements & ID Registry (Single Source of Truth)

> **Rule for all four students:** every ID used in any chapter **must** be defined here first. To add or change an ID, edit this file in the same commit and record the change in the changelog at the bottom. `tools/check_consistency.py` checks this automatically.
>
> **Owners:** OBJ/MOD were fixed from the proposal by the project lead. The FR/NFR baseline comes from **Chapter 1 (Iqra Kiran)** findings and is formalized by **Chapter 2 (Atiqa)**. UC IDs belong to **Chapter 3 (Samreen)**. Entity names belong to **Chapter 4 (Mariyam)**.

## 1. ID conventions

| Item | Format | Example |
|---|---|---|
| Objective | `OBJ-n` | OBJ-3 |
| Module | `MOD-nn` | MOD-07 |
| Functional requirement | `FR-nn-nn` (module-sequence) | FR-07-02 |
| Non-functional requirement | `NFR-nn` | NFR-02 |
| Use case | `UC-nn` | UC-12 |
| Actor | `ACT-n` | ACT-2 |
| Technical decision | `TD-nn` | TD-02 |
| Open question | `OQ-nn` | OQ-01 |
| Entity (database / class) | PascalCase singular | `Place`, `Trip` |

**Platform codes:** **B** = Both (Web + Mobile), **W** = Web only, **M** = Mobile only, **A** = Admin console (Web).
**Priority (MoSCoW):** **M** = Must, **S** = Should, **C** = Could.

## 2. Objectives (from proposal §P.4)

| ID | Objective (short form) |
|---|---|
| OBJ-1 | Smart budget planning: cost estimation (transport, accommodation, food, activities) and budget-based travel packages |
| OBJ-2 | Personalized day-by-day itinerary from destination, time, budget and preferences |
| OBJ-3 | AI photo recognition of supported landmarks, with verified historical and cultural information |
| OBJ-4 | Tourism information in English and Urdu |
| OBJ-5 | Essential travel information: attractions, activities, estimated costs, safety and emergency details |

## 3. Actors

| ID | Actor | Description | Platforms |
|---|---|---|---|
| ACT-1 | Guest | Unregistered visitor who can browse public tourism information | Web, Mobile |
| ACT-2 | Registered User (Tourist) | Signed-up traveler who uses all planning, AI and personal features | Web, Mobile |
| ACT-3 | Admin | Team or content manager who maintains the verified tourism and heritage database (proposal Gantt task 4, "Admin Module") | Web (Admin console) |
| ACT-4 | Map Service | OpenStreetMap tiles and routing (external system) | – |
| ACT-5 | Weather Service | Free weather API (external system) | – |
| ACT-6 | AI Services | Landmark recognition model, chatbot (RAG) and recommendation engine (internal subsystem) | – |

## 4. Modules

| ID | Module | Main objectives | Proposal source |
|---|---|---|---|
| MOD-01 | Account & Profile Management | OBJ-2, OBJ-4 | Scope: "register, log in, manage profiles"; intro: "age and travel interests" |
| MOD-02 | Destinations & Places | OBJ-5 | Scope: "information about tourist and historical places … search and filter by interest" |
| MOD-03 | Trip Planner (Itinerary) | OBJ-2 | OBJ-2; scope: "plan their trips according to interests and budget" |
| MOD-04 | Budget Planner & Expense Tracker | OBJ-1 | OBJ-1; scope: "manage travel budget and track expenses" |
| MOD-05 | Restaurants, Activities, Rentals & Tour Packages | OBJ-1, OBJ-5 | Intro and problem description |
| MOD-06 | Maps & Nearby Places | OBJ-5 | Scope: "display maps, nearby places"; methodology: "Maps & Routes" |
| MOD-07 | AI Camera: Heritage Recognition | OBJ-3 | OBJ-3; scope: "AI camera for selected landmarks" |
| MOD-08 | AI Tourism Chatbot | OBJ-2, OBJ-4, OBJ-5 | Scope: "AI tourism chatbot will answer questions and offer recommendations" |
| MOD-09 | Personalized Recommendations | OBJ-1, OBJ-2 | Intro: "personalized suggestions based on budget, destination, duration, interests" |
| MOD-10 | Guide Videos, Reviews/Ratings & Booking Records | OBJ-5 | Intro: "guide videos, booking records, reviews, and ratings" |
| MOD-11 | Safety, Emergency, Weather & Language | OBJ-4, OBJ-5 | OBJ-4, OBJ-5; methodology: "Weather" |
| MOD-12 | Admin Content Management | OBJ-3, OBJ-5 | Gantt task 4, "Admin Module"; "prepared and verified database" |

## 5. Functional requirements (final, Chapter 2)

> Chapter 1 gathered this baseline and Chapter 2 formalized it into detailed SRS statements (`docs/02-chapter2-srs/chapter2.md` §2.3). **Final as of 2026-12-21:** no FR was added, removed or renumbered, and no priority or platform changed. Each FR traces to the proposal (Chapter 1 §1.8) and to the objectives (Chapter 2 §2.6).

| ID | Requirement (short) | Platform | Priority | OBJ |
|---|---|---|---|---|
| FR-01-01 | Register an account (name, email, password, age, travel interests) | B | M | OBJ-2 |
| FR-01-02 | Log in and log out with the shared account on web and mobile | B | M | – |
| FR-01-03 | Reset a forgotten password through email | B | S | – |
| FR-01-04 | View and update profile, interests and preferred language (EN/UR) | B | M | OBJ-2, OBJ-4 |
| FR-01-05 | Browse public tourism information as a guest without logging in | B | S | OBJ-5 |
| FR-02-01 | Search destinations and places by keyword | B | M | OBJ-5 |
| FR-02-02 | Filter places by interest/category and city | B | M | OBJ-5 |
| FR-02-03 | View place details (description, images, location, timings, estimated entry cost) | B | M | OBJ-5 |
| FR-02-04 | Save and remove favorite places | B | M | – |
| FR-03-01 | Create a trip (destination, dates/duration, budget, interests) | B | M | OBJ-2 |
| FR-03-02 | Automatically generate a day-by-day itinerary | B | M | OBJ-2 |
| FR-03-03 | Edit an itinerary (add, remove, reorder stops) | B | S | OBJ-2 |
| FR-03-04 | View, save and delete planned trips ("My Trips") | B | M | OBJ-2 |
| FR-04-01 | Estimate trip cost by category (transport, accommodation, food, activities) | B | M | OBJ-1 |
| FR-04-02 | Set a budget for a trip | B | M | OBJ-1 |
| FR-04-03 | Record expenses and track spending against the budget, with an overspend alert | B | M | OBJ-1 |
| FR-04-04 | Generate budget-based travel packages / options | B | S | OBJ-1 |
| FR-05-01 | Browse restaurants, cafés and local food at a destination | B | M | OBJ-5 |
| FR-05-02 | Browse fun activities at a destination | B | M | OBJ-5 |
| FR-05-03 | View vehicle rental options (type, estimated price, contact) | B | S | OBJ-1 |
| FR-05-04 | View tour packages (details and estimated price) | B | S | OBJ-1 |
| FR-06-01 | Show places and services on an interactive map | B | M | OBJ-5 |
| FR-06-02 | Show nearby places, restaurants and activities based on location (device GPS on mobile, browser location or chosen point on web) | B | M | OBJ-5 |
| FR-06-03 | Show the route between the user and a place, or between itinerary stops | B | S | OBJ-2 |
| FR-07-01 | Capture a photo (native camera on mobile, webcam on web) or upload an image | B | M | OBJ-3 |
| FR-07-02 | Identify a supported landmark and return a confidence score | B | M | OBJ-3 |
| FR-07-03 | Show verified heritage information (name, location, history, significance, key facts) from the database | B | M | OBJ-3 |
| FR-07-04 | Clearly inform the user when the image is not recognized or the landmark is unsupported | B | M | OBJ-3 |
| FR-07-05 | Open the place details and map from a recognition result | B | S | OBJ-3 |
| FR-08-01 | Ask travel questions to the chatbot in natural language (English/Urdu) | B | M | OBJ-4 |
| FR-08-02 | Chatbot answers grounded in the system's tourism database (RAG), not invented facts | B | M | OBJ-5 |
| FR-08-03 | Chatbot helps with trip planning using budget, destination, duration and interests | B | S | OBJ-2 |
| FR-08-04 | Keep chat history for the logged-in user | B | C | – |
| FR-09-01 | Personalized recommendations of places and activities from interests, budget, destination and duration | B | M | OBJ-2 |
| FR-09-02 | Show recommendations on the home/dashboard screen | B | S | OBJ-2 |
| FR-10-01 | Watch guide videos for destinations and places | B | S | OBJ-5 |
| FR-10-02 | Rate and review places and services | B | S | – |
| FR-10-03 | View reviews and average ratings | B | M | OBJ-5 |
| FR-10-04 | Create and view booking records (reservation records only, no real payment) | B | S | OBJ-1 |
| FR-11-01 | View safety and emergency information for a destination (helplines, hospitals, police) | B | M | OBJ-5 |
| FR-11-02 | View weather information for a destination | B | S | OBJ-5 |
| FR-11-03 | Switch the interface and content language between English and Urdu | B | M | OBJ-4 |
| FR-12-01 | Admin logs in to the Admin console with role-based access | A | M | – |
| FR-12-02 | Admin manages places and heritage records (create, update, delete, verify) | A | M | OBJ-3, OBJ-5 |
| FR-12-03 | Admin manages restaurants, activities, rentals, tour packages and cost data | A | M | OBJ-1, OBJ-5 |
| FR-12-04 | Admin manages guide videos and safety information | A | S | OBJ-5 |
| FR-12-05 | Admin moderates reviews and manages user accounts (activate/block) | A | S | – |
| FR-12-06 | Admin manages landmark reference images and refreshes the chatbot knowledge index | A | S | OBJ-3 |

## 6. Non-functional requirements (final, Chapter 2)

> Final as of 2026-12-21. The full statement and verification method of each NFR are in Chapter 2 §2.5; the fit criterion below is its short, measurable form.

| ID | Category | Requirement (short) | Fit criterion (Ch2 §2.5) |
|---|---|---|---|
| NFR-01 | Performance | Normal pages and API calls respond within 3 s; AI Camera results within 10 s; chatbot first response within 8 s (typical conditions) | 95 % of pages/API calls ≤ 3 s; AI Camera ≤ 10 s; chatbot first response ≤ 8 s; itinerary ≤ 10 s (≤ 7 days), 50 concurrent users |
| NFR-02 | Security | Passwords hashed (bcrypt/argon2); JWT access/refresh tokens; HTTPS only; role-based access (User/Admin) | Argon2id/bcrypt hashes; access token 15 min, refresh 7 days with rotation; HTTPS; admin endpoints refuse non-admins (403); no access to other users’ records; 5 login attempts/min |
| NFR-03 | Usability | A first-time user can plan a trip without training; responsive web layout; touch-friendly mobile UI | ≥ 80 % of new test users (≥ 5 per platform) plan a trip unaided in ≤ 5 min and recognize a landmark in ≤ 2 min; 360–1920 px; touch targets ≥ 44 pt; WCAG 2.1 AA |
| NFR-04 | Localization | Full English and Urdu support, including right-to-left (RTL) layout for Urdu | 100 % of UI strings in en and ur; RTL Urdu screens; Urdu text on every verified heritage record; chatbot replies in the question’s language |
| NFR-05 | Reliability of information | Heritage and historical facts are shown only from admin-verified records; AI must not invent facts | 0 unverified heritage facts shown; ≥ 90 % of chatbot test answers grounded; wrong landmark accepted in < 5 % of test photos; second-admin verification (TD-20) |
| NFR-06 | Availability | Target 99% uptime during evaluation; graceful error messages when AI or external services are down | ≥ 99 % uptime in evaluation; rest of system works when AI/external services are down; daily restorable backup |
| NFR-07 | Scalability | Stateless API containers that scale horizontally; Redis caching of frequent queries | Stateless API; second container by configuration only; Redis caching; ≥ 50 concurrent users on one VM within NFR-01 |
| NFR-08 | Portability / Compatibility | Web: latest Chrome, Edge, Firefox, Safari. Mobile: Android 10+ and iOS 15+ | All Must FRs pass on the latest two versions of Chrome, Edge, Firefox, Safari and on Android 10/latest and iOS 15/latest |
| NFR-09 | Maintainability | Modular services, shared TypeScript types/API client for web and mobile, documented REST API (OpenAPI) | Monorepo per module; shared TS types/client; every endpoint in OpenAPI; ≥ 60 % backend line coverage; lint passes in CI |
| NFR-10 | Privacy | Uploaded photos are used only for recognition and are not stored without consent; personal data is not shared | Photos not stored without opt-in, EXIF removed when stored; minimal personal data; nothing shared with third parties; account deletion removes personal records |
| NFR-11 | Cost constraint | Only open-source tools and free-tier services; no costly commercial APIs (proposal out-of-scope) | Only open-source libraries/models and free or free-tier services; no paid commercial API calls |

## 7. Use cases

> Defined by **Chapter 3 (Samreen)**. Descriptions, diagrams and the full FR → UC matrix are in `docs/03-chapter3-analysis/chapter3.md`. Platform codes as in §1.

| ID | Use case | Primary actor | Platform | FRs |
|---|---|---|---|---|
| UC-01 | Register account | ACT-1 | B | FR-01-01 |
| UC-02 | Log in / log out | ACT-2 | B | FR-01-02 |
| UC-03 | Reset password | ACT-2 | B | FR-01-03 |
| UC-04 | Manage profile & preferences | ACT-2 | B | FR-01-04 |
| UC-05 | Browse as guest | ACT-1 | B | FR-01-05 |
| UC-06 | Search & filter places | ACT-1 | B | FR-02-01, FR-02-02 |
| UC-07 | View place details | ACT-1 | B | FR-02-03 |
| UC-08 | Manage favorites | ACT-2 | B | FR-02-04 |
| UC-09 | Create trip & generate itinerary | ACT-2 | B | FR-03-01, FR-03-02 |
| UC-10 | Edit itinerary | ACT-2 | B | FR-03-03 |
| UC-11 | Manage My Trips | ACT-2 | B | FR-03-04 |
| UC-12 | Set budget & estimate cost | ACT-2 | B | FR-04-01, FR-04-02 |
| UC-13 | Record expense & track spending | ACT-2 | B | FR-04-03 |
| UC-14 | View budget-based packages | ACT-2 | B | FR-04-04, FR-05-04 |
| UC-15 | Browse restaurants, activities & rentals | ACT-1 | B | FR-05-01..03 |
| UC-16 | View map & nearby places | ACT-1 | B | FR-06-01, FR-06-02 |
| UC-17 | View route | ACT-1 | B | FR-06-03 |
| UC-18 | Recognize landmark (AI Camera) | ACT-1 | B | FR-07-01..05 |
| UC-19 | Ask chatbot | ACT-1 | B | FR-08-01..03 |
| UC-20 | View chat history | ACT-2 | B | FR-08-04 |
| UC-21 | View recommendations | ACT-2 | B | FR-09-01, FR-09-02 |
| UC-22 | Watch guide video | ACT-1 | B | FR-10-01 |
| UC-23 | Rate & review | ACT-2 | B | FR-10-02 |
| UC-24 | View reviews & ratings | ACT-1 | B | FR-10-03 |
| UC-25 | Manage booking records | ACT-2 | B | FR-10-04 |
| UC-26 | View safety & emergency info | ACT-1 | B | FR-11-01 |
| UC-27 | View weather | ACT-1 | B | FR-11-02 |
| UC-28 | Switch language (EN/UR) | ACT-1 | B | FR-11-03 |
| UC-29 | Admin log in | ACT-3 | A | FR-12-01 |
| UC-30 | Manage places & heritage records | ACT-3 | A | FR-12-02 |
| UC-31 | Manage services, packages & cost data | ACT-3 | A | FR-12-03 |
| UC-32 | Manage guide videos & safety info | ACT-3 | A | FR-12-04 |
| UC-33 | Moderate reviews & manage users | ACT-3 | A | FR-12-05 |
| UC-34 | Manage landmark images & refresh knowledge index | ACT-3 | A | FR-12-06 |

*ACT-1 (Guest) use cases are also available to ACT-2, which specializes ACT-1.*

## 8. Entities (final, Chapter 4)
*Finalized by Chapter 4 (Mariyam), §4.6.2. Table names are the snake_case form of the entity name, except `User` → `app_user` (reserved word). Full columns in `docs/04-chapter4-design/schema.sql`.*

`User`, `RefreshToken`, `PasswordResetToken`, `UserInterest`, `Category`, `Destination`, `Place`, `PlaceImage`, `Favorite`, `HeritageInfo`, `LandmarkReferenceImage`, `RecognitionLog`, `Service` (restaurant/café/activity/rental/accommodation), `TourPackage`, `TransportFare`, `Trip`, `TripInterest`, `ItineraryItem`, `Budget`, `Expense`, `Review`, `BookingRecord`, `GuideVideo`, `SafetyInfo`, `ChatSession`, `ChatMessage`.

*Added to the Chapter 1 candidate list:* `RefreshToken`, `PasswordResetToken`, `Destination`, `TransportFare`, `TripInterest`.

## Changelog
| Date | Change | By |
|---|---|---|
| 2026-12-19 | Initial registry: OBJ, ACT, MOD, FR/NFR baseline from the proposal | Iqra Kiran / Ch1 |
| 2026-12-21 | §7: added use cases UC-01..UC-34, each mapped to FRs (all 48 FRs covered) | Samreen / Ch3 |
| 2026-12-21 | §8 finalized: 26 entities (added RefreshToken, PasswordResetToken, Destination, TransportFare, TripInterest); table naming rule | Mariyam / Ch4 |
| 2026-12-21 | §5–§6 finalized by the SRS: no ID, priority or platform changed; fit-criterion column added to §6 | Atiqa / Ch2 |
