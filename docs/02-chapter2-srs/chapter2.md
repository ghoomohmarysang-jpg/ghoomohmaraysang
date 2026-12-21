# Chapter 2: Software Requirement Specification

> **Prepared by:** Atiqa (Student 2) · **Reviewed by:** Samreen (Student 3)
> **Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
> **Platforms covered:** Web Application, Mobile Application (Android/iOS) and the web-only Admin console, on one shared backend
> **Template:** IEEE Std 830-1998 (TD-10). It can be remapped to the university's SRS sample when that is provided (OQ-01).

**Revision history**

| Version | Date | Author | Change |
|---|---|---|---|
| 1.0 | 2026-12-21 | Atiqa | First complete SRS: formalizes the Chapter 1 baseline (48 FRs, 11 NFRs) for both platforms; aligned with Chapter 3 use cases and Chapter 4 design decisions |
| 1.3 | 2026-12-21 | Mariyam (cross-chapter update) | Landmark list confirmed (TD-21, TD-08 Accepted, OQ-02 closed); TD-12 Accepted |
| 1.2 | 2026-12-21 | Mariyam (cross-chapter update) | OQ-04 answered (TD-13 approved), OQ-08 answered (reviews shown at once, TD-22), landmark shortlist proposed (TD-21) |
| 1.1 | 2026-12-21 | Samreen (review) | Peer review: age range (FR-01-01) and trip duration/travellers (FR-03-01) aligned with the Chapter 4 schema; review moderation timing raised as OQ-08 |

---

## 2.1 Introduction

### 2.1.1 Purpose

This Software Requirements Specification (SRS) states completely and verifiably **what** Ghoomo Hamary Sang must do and the qualities it must have. It covers the **web application**, the **mobile application** for Android and iOS, the **Admin console**, and the **shared backend and AI services** that all three use.

The intended readers are:

| Reader | Uses this SRS to |
|---|---|
| FYP supervisor and evaluators | Check that the scope matches the approved proposal and that each requirement can be tested |
| Team: analysis (Chapter 3) | Model every functional requirement as a use case (FR → UC, Chapter 3 §3.8) |
| Team: design (Chapter 4) | Design the architecture, database, API and screens that satisfy each requirement |
| Team: development and testing | Implement the features and write acceptance tests against the measurable criteria in §2.3 and §2.5 |

### 2.1.2 Scope

**Product name:** Ghoomo Hamary Sang ("roam with us"): an AI tourism and travel planning system with AI heritage recognition.

**What the product does.** In one system, available on a computer and on a phone with one shared account, a traveler can:

- find tourist and heritage places, restaurants, activities, vehicle rentals and tour packages at selected Pakistani destinations (TD-08);
- create a trip and receive an automatically generated, editable, day-by-day itinerary that fits a budget;
- estimate trip cost by category, set a budget, record expenses and get an alert on overspending;
- see places on a map, find what is nearby and view routes;
- photograph a supported landmark and receive **verified** historical information about it (AI Camera);
- ask an AI chatbot travel questions in English or Urdu and get answers grounded in the system's own data;
- read and write reviews, watch guide videos, keep booking records, and view safety, emergency and weather information;
- use the whole interface in English or Urdu.

Admins maintain the verified tourism and heritage database through a web-only Admin console.

**Benefits and objectives.** The product addresses objectives OBJ-1 to OBJ-5 of the proposal (registry §2). §2.6 traces every functional requirement to these objectives.

**Out of scope (from the proposal and Chapter 1 §1.7.1).** The product does **not** include:

- real payments or real reservations (booking records are notes only);
- real-time availability or pricing from third parties;
- recognition of landmarks outside the supported list;
- professional travel-agent services;
- paid commercial APIs;
- offline operation, beyond what the mobile app caches for display (Chapter 4 §4.10.1).

### 2.1.3 Definitions, acronyms and abbreviations

Project terms (AI Camera, RAG, JWT, PostGIS, RTL and others) are defined in the shared glossary, `docs/shared/glossary.md`. Terms used in this SRS:

| Term | Meaning in this SRS |
|---|---|
| **shall** | A mandatory requirement. Each "shall" statement in §2.3 and §2.5 is tested on its own |
| **should** / **may** | A recommended or optional behaviour; not a pass/fail acceptance criterion |
| FR / NFR | Functional / non-functional requirement, with the IDs `FR-nn-nn` / `NFR-nn` from the registry |
| Platform code | **B** = both web and mobile, **W** = web only, **M** = mobile only, **A** = Admin console (web) |
| Priority (MoSCoW) | **M** = Must, **S** = Should, **C** = Could (registry §1) |
| Verified record | A heritage or place record that a second admin has approved (TD-20); only verified records are shown to users |
| Published | A content record (place, service, package, video, safety entry) that an admin has made visible to users |
| Supported landmark | A landmark that the recognition model was trained on and that has a verified `HeritageInfo` record (OQ-02) |
| Typical conditions | The evaluation set-up of Chapter 4 §4.3 (one 4 vCPU / 8 GB VM), up to 50 concurrent users, a 4G or broadband connection |
| PKR | Pakistani rupee, the currency for all costs and budgets |

### 2.1.4 References

1. IEEE Std 830-1998, *IEEE Recommended Practice for Software Requirements Specifications*.
2. Project Proposal: `docs/00-proposal/proposal.md`.
3. Chapter 1: Gathering & Analyzing Information (needs N1–N11, requirement baseline, feasibility): `docs/01-chapter1-gathering-analyzing/chapter1.md`.
4. Chapter 3: Analysis (use cases UC-01..UC-34): `docs/03-chapter3-analysis/chapter3.md`.
5. Chapter 4: Design (architecture, API, security, UI): `docs/04-chapter4-design/chapter4.md`.
6. Shared references: requirements registry, platform matrix, technical decisions (TD-01..TD-20), glossary and open questions, all in `docs/shared/`.
7. W3C (2018). *Web Content Accessibility Guidelines (WCAG) 2.1*.
8. OpenStreetMap Foundation. *OpenStreetMap copyright and licence (ODbL)*: attribution requirements for map data.

### 2.1.5 Overview of this SRS

§2.2 describes the product in general terms: its context, its main functions, its users, its operating environment, its constraints and its assumptions. §2.3 states the functional requirements, one table per module (MOD-01..MOD-12). §2.4 specifies the external interfaces. §2.5 states the non-functional requirements with measurable criteria. §2.6 traces the requirements to the objectives.

**Relation to the registry.** `docs/shared/requirements-registry.md` (§5–§6) holds the short form of every requirement. This chapter holds the full statement. The IDs, priorities and platforms are the same in both places; if they ever differ, the registry wins and this chapter is corrected.

---

## 2.2 Overall Description

### 2.2.1 Product perspective

Ghoomo Hamary Sang is a **new, self-contained product**. It does not replace an existing system. It consists of two client applications and a shared server side (TD-01):

- a **Web Application** (Next.js), which also contains the Admin console (TD-04);
- a **Mobile Application** for Android and iOS (React Native with Expo, TD-02);
- a **shared backend** (FastAPI REST API `/api/v1`), with one PostgreSQL/PostGIS database, Redis and one JWT authentication system;
- internal **AI Services** (ACT-6): landmark recognition, the RAG chatbot and the recommendation/itinerary engine.

The system depends on three external services: a map service (ACT-4: OpenStreetMap tiles, OSRM routing), a weather service (ACT-5: Open-Meteo) and an email (SMTP) service for password-reset links. Figure 2.1 shows the system boundary, the users and the external systems.

![Figure 2.1: System context diagram](../diagrams/rendered/ch2-context.png)

**Platform split.** Both clients offer every tourist feature; they differ in how each feature is delivered (see `docs/shared/platform-matrix.md`). In short, the web application is optimized for **planning** (large screen, side-by-side itinerary and map, budget charts) and for **administration**. The mobile application is optimized for **use during the trip**: native camera for the AI Camera, GPS for nearby places and routes, quick expense entry and one-tap emergency calls. A user's trips, budgets, favorites, bookings and histories are stored on the server, so they appear on both devices.

### 2.2.2 Product functions

The functions are grouped into the twelve modules of the registry (§4). Each module is specified in detail in §2.3.

| Module | Main functions | Objectives |
|---|---|---|
| MOD-01 Account & Profile | Register, log in/out on both platforms with one account, reset password, manage profile, interests and language, browse as guest | OBJ-2, OBJ-4 |
| MOD-02 Destinations & Places | Search, filter, view place details, save favorites | OBJ-5 |
| MOD-03 Trip Planner | Create a trip, generate a day-by-day itinerary, edit it, manage My Trips | OBJ-2 |
| MOD-04 Budget & Expenses | Estimate cost by category, set budget, record expenses with overspend alert, budget-based packages | OBJ-1 |
| MOD-05 Services & Packages | Browse restaurants, activities, vehicle rentals and tour packages | OBJ-1, OBJ-5 |
| MOD-06 Maps & Nearby | Interactive map, nearby search by location, routes | OBJ-5 |
| MOD-07 AI Camera | Capture/upload a photo, identify a supported landmark, show verified heritage information or a clear "not recognized" message | OBJ-3 |
| MOD-08 AI Chatbot | Answer travel questions in English/Urdu from the system's data, help plan trips, keep history | OBJ-2, OBJ-4, OBJ-5 |
| MOD-09 Recommendations | Personalized places and activities on the home screen | OBJ-1, OBJ-2 |
| MOD-10 Videos, Reviews & Bookings | Guide videos, ratings and reviews, booking records (no payment) | OBJ-5 |
| MOD-11 Safety, Weather & Language | Safety and emergency information, weather, English/Urdu switch | OBJ-4, OBJ-5 |
| MOD-12 Admin Content Management | Admin login, manage and verify content, moderate reviews and users, manage landmark images and the chatbot index | OBJ-3, OBJ-5 |

### 2.2.3 User classes and characteristics

| Actor | User class | Characteristics | Access | Platforms |
|---|---|---|---|---|
| ACT-1 | **Guest** | Any visitor; no account; may be a first-time user with no training; may prefer Urdu | Public content, map, safety, weather; the AI Camera and the chatbot without any saved history (TD-12, TD-19) | Web, Mobile |
| ACT-2 | **Registered User (Tourist)** | Domestic tourists, students and budget travelers, families, heritage enthusiasts (Chapter 1 Table 1.1). Ordinary smartphone and web skills; plans on a computer and travels with a phone | Everything a Guest can do, plus trips, budgets, expenses, favorites, reviews, booking records, recommendations and histories, limited to their own records | Web, Mobile |
| ACT-3 | **Admin** | Member of the team or a content manager; trained in using the console; checks facts against stated sources | All content management; heritage verification needs a **second** admin (TD-20); no access to users' private trips | Web (Admin console) only (TD-04) |

The **Registered User specializes the Guest**: anything a guest can do, a registered user can also do. The supporting actors (ACT-4 Map Service, ACT-5 Weather Service, ACT-6 AI Services) are systems, not user classes; they are specified as interfaces in §2.4.3.

**Most important user class.** The Registered User is the main target of the product. When requirements conflict, the needs of the Registered User on the **mobile** platform during a trip take priority for performance and simplicity (Chapter 1 §1.9).

### 2.2.4 Operating environment

| Component | Environment |
|---|---|
| Web client | Latest two major versions of Google Chrome, Microsoft Edge, Mozilla Firefox and Safari, on Windows, macOS, Linux, Android and iOS. Screen widths from 360 px (phone browser) to 1920 px (desktop). JavaScript enabled. Webcam optional (AI Camera capture) |
| Mobile client | Android 10 (API 29) or later; iOS 15 or later. Camera and GPS recommended (needed for native capture and GPS-based nearby search). Distributed as an APK / Expo Go build for the demo; store publishing optional (Chapter 1 §1.10.3) |
| Admin console | The same browsers as the web client, on a desktop or laptop screen (≥ 1280 px wide) |
| Server | Linux VM (Ubuntu LTS) on AWS or GCP (student credits), about 4 vCPU / 8 GB RAM, running Docker Compose: Nginx, Next.js (Node 20), FastAPI (Python 3.11), AI service (PyTorch, FAISS; CPU by default), PostgreSQL 16 + PostGIS 3, Redis 7 (Chapter 4 §4.3) |
| Network | Internet connection on the client (4G/broadband). All client–server traffic over HTTPS |

### 2.2.5 Design and implementation constraints

| # | Constraint | Source |
|---|---|---|
| C-1 | Only open-source software and free or free-tier services; no paid commercial APIs (maps, AI models, weather) | Proposal out-of-scope; NFR-11 |
| C-2 | One backend, one database and one authentication system shared by the web and mobile clients | TD-01, TD-05 |
| C-3 | Technology stack: Next.js + TypeScript (web), React Native + Expo + TypeScript (mobile), Python FastAPI (backend), PostgreSQL + PostGIS, Redis, Hugging Face/PyTorch, FAISS, scikit-learn | Proposal stack; TD-02 |
| C-4 | Monorepo with shared TypeScript types and API client | TD-03 |
| C-5 | The Admin console is available on the web only | TD-04 |
| C-6 | Heritage and historical facts come only from admin-verified database records; the AI identifies a landmark but never writes its history | Proposal; TD-06; NFR-05 |
| C-7 | A heritage record must be verified by a second admin, not its submitter | TD-20 |
| C-8 | The AI Camera supports only a defined list of landmarks (20 landmarks in 10 destinations, Chapter 4 Table 4.12a) | TD-08, TD-21; OQ-02 |
| C-9 | No real payment processing; booking records are informational only | Proposal out-of-scope |
| C-10 | OpenStreetMap data must be shown with the required attribution ("© OpenStreetMap contributors") on every map | ODbL licence; Chapter 1 §1.10.5 |
| C-11 | The full interface must work in English and Urdu, including right-to-left layout | OBJ-4; NFR-04 |
| C-12 | Development within the 7-month schedule (M1–M7) by a team of four | Proposal Gantt chart |

### 2.2.6 User documentation

The product will include: (1) short in-app help hints on the first use of the trip wizard, the AI Camera and the chatbot, in English and Urdu; (2) a one-page user guide for each platform; (3) an Admin console guide covering content entry and the four-eyes verification steps; (4) the API reference generated by FastAPI (OpenAPI) for the team.

### 2.2.7 Assumptions and dependencies

| # | Assumption or dependency | Effect if false |
|---|---|---|
| D-1 | The team prepares and verifies tourism, cost and heritage data for the selected destinations before the demo | Itineraries, estimates and the chatbot would have too little data; FR-03-02, FR-04-01 and FR-08-02 depend on it |
| D-2 | The 20 supported landmarks confirmed by the team (TD-21, OQ-02) stay feasible to photograph and document | The landmark dataset and model cannot be finalized (FR-07-02) |
| D-3 | Open-Meteo (weather) and OSRM (routing) stay available within their free usage limits. *The supervisor approved both on 2026-12-21 (TD-13, OQ-04)* | Another free service must be chosen; FR-06-03 and FR-11-02 keep the same behaviour |
| D-4 | Free GPU time (Colab/Kaggle) is enough to fine-tune the recognition model | Use the smaller EfficientNet-B0 fallback (TD-15) |
| D-5 | A free SMTP service is available for password-reset emails | FR-01-03 (Should) is delayed; admins can reset accounts manually |
| D-6 | Users have an Internet connection while using the system | Only cached mobile content is visible offline |
| D-7 | The survey and interviews (OQ-03) confirm the priorities derived in Chapter 1 | Priorities in §2.3 may be changed through the registry; IDs stay the same |
| D-8 | A small open-source language model gives acceptable answers in Urdu on the available hardware (TD-16) | Chatbot answers may be limited to retrieved records shown as a list (Chapter 4 §4.8.2, ground check) |

### 2.2.8 Apportioning of requirements

All requirements marked **M** (Must) are in the first release. **S** (Should) requirements are planned for the first release but can be delayed if the schedule slips; **C** (Could) requirements are delivered only if time allows. Requirements listed as out of scope in §2.1.2 are not planned for any release in this project.

---

## 2.3 Functional Requirements

### 2.3.1 How to read the tables

Each module has one table. Every row is one requirement with its registry ID, a full "shall" statement, its main input and output, its priority and its platform. Notes under each table give the **web vs mobile** differences and the business rules that apply.

**Priorities.** The priority of each FR is set individually and is final in the registry (§5). It can differ from the priority of the user need it came from in Chapter 1 §1.7.1. For example, need N5 (chatbot) is *Should*, but FR-08-01 and FR-08-02 are *Must*: if the chatbot is delivered, it must accept English/Urdu questions and must answer only from the system's data. Other FRs (for example FR-10-03 and FR-02-04) are *Must* because a *Must* need also depends on them (N1, N3).

**Common rules for every FR.**

- **R-1 Language.** Every screen, message and content field is shown in the user's selected language (English or Urdu, FR-11-03). Content without an Urdu version is shown in English.
- **R-2 Validation.** Invalid input is rejected with a message next to the field, in the selected language, and nothing is saved.
- **R-3 Ownership.** A registered user can see and change only their own trips, budgets, expenses, favorites, bookings and histories.
- **R-4 Published data only.** Users see only published content and verified heritage records (NFR-05).
- **R-5 Guest prompt.** When a guest chooses a feature that needs an account, the system asks the guest to log in or register and then returns them to the same screen.

### 2.3.2 MOD-01 Account & Profile Management

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-01-01 | The system shall let a guest register an account with name, email, password, age, travel interests and preferred language. The email shall be unique, the password at least 8 characters with at least one letter and one digit, and the age, if given, between 10 and 120. The password shall be stored only as a hash | Registration form | New account; confirmation and login screen with the email filled in | M | B |
| FR-01-02 | The system shall let a registered user log in with email and password and log out, using the **same account on web and mobile**. After login the user shall receive an access token and a refresh token; the client shall renew the access token silently while the refresh token is valid. A blocked account shall not be able to log in | Email, password | Signed-in session; home screen. On logout, tokens removed from the device and revoked | M | B |
| FR-01-03 | The system shall let a user request a password reset by email. The system shall send a single-use link valid for 30 minutes and shall show the same message whether or not the email is registered. After a reset, all existing sessions of the account shall be signed out | Email; new password | Reset email; new password set | S | B |
| FR-01-04 | The system shall let a registered user view and update their name, age, travel interests and preferred language (English/Urdu), and delete their account. Deleting the account shall delete the user's trips, expenses, favorites and chat history | Profile form | Updated profile; account deleted on request | M | B |
| FR-01-05 | The system shall let a guest browse destinations, places, services, packages, maps, guide videos, reviews, safety information and weather, and use the AI Camera and the chatbot, without logging in. Nothing shall be saved for a guest (TD-12, TD-19) | – | Public content and AI results | S | B |

*Web:* tokens in httpOnly secure cookies; registration and profile as web pages. *Mobile:* tokens in Expo SecureStore; the user stays signed in after restarting the app until the refresh token expires (TD-05). A "continue as guest" option is on the welcome screen.

### 2.3.3 MOD-02 Destinations & Places

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-02-01 | The system shall let any user search destinations and places by keyword (name, city or interest), matching names in both English and Urdu, and tolerating minor spelling differences | Keyword | List of matching places (name, image, city, category, average rating), 20 per page | M | B |
| FR-02-02 | The system shall let any user filter places by one or more interest categories and by city, and clear the filters | Category, city | Filtered list | M | B |
| FR-02-03 | The system shall show the details of a place: description, images, location on a small map, opening times, estimated entry cost in PKR, average rating, and links to heritage information, guide videos, reviews and directions | Selected place | Place details screen | M | B |
| FR-02-04 | The system shall let a registered user add a place to favorites, remove it, and view the list of favorites | Place; add/remove | Updated favorites list | M | B |

*Web:* search bar with a side filter panel and a grid of cards; detail page with gallery. *Mobile:* search screen with filter chips, scrollable cards, swipeable gallery. If nothing matches, the system says so and suggests popular places or removing filters.

### 2.3.4 MOD-03 Trip Planner (Itinerary)

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-03-01 | The system shall let a registered user create a trip with a title, origin city, destination, start date, duration (1–30 days) or end date, number of travellers (1–20), total budget in PKR and interests (pre-filled from the profile). The end date shall not be before the start date and the budget shall be positive | Trip wizard | Trip saved as **Draft** | M | B |
| FR-03-02 | The system shall automatically generate a day-by-day itinerary for a trip from the destination, duration, budget and interests. Each day shall list stops with a planned time, and the itinerary shall respect the budget and the opening times of places. If the budget is too low for a minimum plan, the system shall show the shortfall and suggest a higher budget, a shorter trip or budget packages (FR-04-04) | Trip | Itinerary with stops per day and cost per day and per category | M | B |
| FR-03-03 | The system shall let a registered user add, remove and reorder the stops of an itinerary, and move a stop to another day. After each change the system shall recalculate times and costs and warn about conflicts (place closed, time overlap) | Edited stop list | Updated itinerary and totals; warnings | S | B |
| FR-03-04 | The system shall let a registered user save a generated itinerary (trip status **Planned**), list their trips ("My Trips"), open a trip, rename it and delete it after confirmation | Trip actions | My Trips list; trip details | M | B |

*Web:* multi-step wizard; itinerary shown side by side with the map; drag-and-drop editing. *Mobile:* step-by-step wizard screens; day tabs; long-press to reorder stops. If the AI service is unavailable, the itinerary is built from places ranked by rating and category only, and the user is told (NFR-06).

### 2.3.5 MOD-04 Budget Planner & Expense Tracker

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-04-01 | The system shall estimate the cost of a trip in PKR by category (transport, accommodation, food, activities) and in total, from the origin, destination, duration, number of travellers and planned stops, using the admin-maintained cost data. A category with no cost data shall be shown as "not available", not guessed | Trip | Category-wise and total estimate | M | B |
| FR-04-02 | The system shall let a registered user set a total budget for a trip, optionally set a limit per category, or accept the estimate as the budget | Budget amounts | Saved budget; budget vs estimate | M | B |
| FR-04-03 | The system shall let a registered user record, edit and delete expenses (amount > 0, category, date, optional note) and shall show spent and remaining amounts in total and per category. When spending reaches the alert threshold (default 90 % of the budget, adjustable between 50 % and 100 %) or exceeds the budget or a category limit, the system shall show an **overspend alert** with the amount concerned | Expense | Updated totals; overspend alert | M | B |
| FR-04-04 | The system shall generate budget-based travel options for a destination, duration, number of travellers and budget: up to three options (economy, standard, comfort) combining transport, accommodation and matching tour packages, keeping only options within the budget, or the closest option with the price difference if none fits | Destination, days, travellers, budget | Up to three package options with estimated prices | S | B |

*Web:* budget dashboard with budget-vs-spent charts and a category breakdown; the alert is a banner. *Mobile:* a quick "Add expense" button, compact progress bars, and the alert as a pop-up with haptic feedback. Expense entry needs a connection; if the device is offline the user is asked to retry.

### 2.3.6 MOD-05 Restaurants, Activities, Rentals & Tour Packages

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-05-01 | The system shall list restaurants, cafés and local food places at a destination with name, cuisine or type, estimated price per person in PKR, location, timings, contact and average rating, filterable by type and maximum price | Destination; filters | Restaurant list and details | M | B |
| FR-05-02 | The system shall list fun activities at a destination with description, estimated price, duration, location and average rating, filterable by interest and price | Destination; filters | Activity list and details | M | B |
| FR-05-03 | The system shall list vehicle rental options at a destination with vehicle type, estimated price per day in PKR and contact details | Destination | Rental list | S | B |
| FR-05-04 | The system shall list tour packages with destination, duration, inclusions, estimated price per person and operator contact, filterable by maximum price and number of days | Filters | Package list and details | S | B |

*Web:* listing pages with filters and sorting. *Mobile:* listing screens with "call" and "open in maps" quick actions. Prices are estimates maintained by admins; the system does not take orders or payments (C-9).

### 2.3.7 MOD-06 Maps & Nearby Places

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-06-01 | The system shall show places, restaurants, activities and other services as markers on an interactive map that can be panned and zoomed; selecting a marker shall show a summary card that links to the details. The map shall show the OpenStreetMap attribution | Map view | Map with markers and summary cards | M | B |
| FR-06-02 | The system shall find published places, restaurants and activities within a radius of a location (default 5 km, adjustable from 1 to 25 km) and show them on the map and in a list sorted by distance, filterable by type. The location is the device GPS on mobile, and the browser location or a point chosen on the map on web. If location is denied, the user can choose a point or a city | Location, radius, types | Nearby markers and distance-sorted list | M | B |
| FR-06-03 | The system shall show the route, distance and estimated travel time between the user's location and a place, and between the stops of an itinerary day. If routing is unavailable, the system shall show the straight-line distance (and, on mobile, an "open in maps" option) | Start and end points, or a trip day | Route line, distance, time | S | B |

*Web:* MapLibre GL JS map. *Mobile:* MapLibre React Native map with the live position on the route.

### 2.3.8 MOD-07 AI Camera: Heritage Recognition

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-07-01 | The system shall let any user capture a photo or choose an existing image for recognition: native camera or gallery on mobile, webcam or file upload on web. Only JPEG, PNG or WebP images up to 5 MB shall be accepted. If camera permission is denied, the system shall explain why it is needed and offer an upload instead | Photo or image file | Image submitted for recognition | M | B |
| FR-07-02 | The system shall identify whether the image shows a supported landmark and return the landmark name with a confidence score (0–100 %). A result shall be accepted only when the confidence and its margin over the next candidate reach the configured thresholds (initially 0.70 and 0.15, TD-15) | Image | Landmark and confidence score, or "not recognized" | M | B |
| FR-07-03 | For an accepted result, the system shall show the verified heritage information of the landmark from the database: name, location, built period, history, significance, key facts and sources, in the selected language. The AI shall not generate any of this text | Recognized landmark | Heritage result card/panel | M | B |
| FR-07-04 | When the confidence is below the threshold, the landmark is not supported, or no verified record exists, the system shall clearly say that the landmark was not recognized or is not supported, give photo tips (light, whole building in frame) and show the list of supported landmarks | Unaccepted result | "Not recognized / not supported" message with tips | M | B |
| FR-07-05 | From a recognition result, the system shall let the user open the place details (FR-02-03) and show the place on the map (FR-06-01) | Result | Place details or map | S | B |

*Mobile (main platform for this feature):* full-screen camera, then a full-screen result card. *Web:* upload or webcam capture with a result panel. **Privacy:** the photo is processed in memory and discarded; it is stored (without location metadata) only if the user ticks "help improve recognition" (NFR-10, TD-17). A registered user's recognition result (not the photo) is logged; nothing is logged for a guest.

### 2.3.9 MOD-08 AI Tourism Chatbot

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-08-01 | The system shall let any user ask travel questions in natural language in English or Urdu (up to 500 characters), and shall reply in the language of the question | Question text | Answer in the same language | M | B |
| FR-08-02 | The chatbot shall answer only from the system's published tourism data and verified heritage records, retrieved for each question (RAG), and shall link to the places it mentions. When no relevant record exists, it shall say that the information is not available instead of inventing an answer. It shall politely decline questions that are not about travel | Question | Grounded answer with source links, or "not available" | M | B |
| FR-08-03 | The chatbot shall help with trip planning: given a destination, duration, budget and interests in the question, it shall suggest places and an approximate cost and offer to open the trip wizard (FR-03-01) with these values | Planning question | Suggested places, approximate cost, link to the wizard | S | B |
| FR-08-04 | The system shall keep the chat history of a registered user, list past sessions and let the user reopen and delete them. No history shall be kept for a guest | Chat sessions | History list; reopened session | C | B |

*Web:* chat panel/page. *Mobile:* chat screen with quick-reply chips. If the assistant does not answer within the time limit (NFR-01), the system shows "the assistant is unavailable, please try again".

### 2.3.10 MOD-09 Personalized Recommendations

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-09-01 | The system shall recommend places and activities to a registered user, ranked by match with the user's or trip's interests, rating, popularity and fit with the budget, for a destination and duration. A guest, or a new user without interests, shall receive popular, highly rated places instead | Interests, budget, destination, duration | Ranked recommendations with the reason (e.g. "matches: history") | M | B |
| FR-09-02 | The system shall show recommendations on the home screen | User context | "Recommended for you" section (web) / "For you" carousel (mobile) | S | B |

### 2.3.11 MOD-10 Guide Videos, Reviews/Ratings & Booking Records

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-10-01 | The system shall let any user watch guide videos linked to a destination or place in an embedded (web) or in-app (mobile) player, and shall show a message if a video is unavailable | Video | Playing video | S | B |
| FR-10-02 | The system shall let a registered user rate a place or service from 1 to 5 stars with an optional comment (up to 1000 characters). One user shall have at most one review per item; a second attempt offers to edit the existing review | Rating, comment | Stored review; updated average rating | S | B |
| FR-10-03 | The system shall show the visible reviews and the average rating (with the number of reviews) of each place and service. Reviews hidden by an admin shall not be shown or counted | Place or service | Review list and average | M | B |
| FR-10-04 | The system shall let a registered user create, view, update and cancel booking records (item, date, number of people, optional reference, linked trip) with status Planned, Confirmed, Cancelled or Completed. The date shall not be in the past at creation. No payment or real reservation shall be made | Booking record form | Stored record; "My Bookings" list | S | B |

### 2.3.12 MOD-11 Safety, Emergency, Weather & Language

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-11-01 | The system shall show safety and emergency information for a destination: helplines, hospitals, police stations and tourist police with phone numbers and locations, plus general safety tips. If the destination has no entries, national helplines shall be shown. On mobile a number can be called with one tap | Destination | Safety and emergency screen | M | B |
| FR-11-02 | The system shall show the current weather and a 5-day forecast for a destination, and "weather unavailable" if the weather service cannot be reached | Destination | Weather widget/card | S | B |
| FR-11-03 | The system shall let any user switch the interface and content language between English and Urdu at any time. Urdu shall use a right-to-left layout and an Urdu font. The choice shall be kept on the device and, for a registered user, saved in the profile | Language choice | Interface and content in the chosen language | M | B |

*Web:* EN/UR toggle in the header. *Mobile:* EN/UR choice on first launch and in Settings; safety numbers are cached so they can be seen without a signal.

### 2.3.13 MOD-12 Admin Content Management (Admin console, web only)

| ID | Requirement | Input | Output | Pri. | Plat. |
|---|---|---|---|---|---|
| FR-12-01 | The system shall let an admin log in to the Admin console; only accounts with the Admin role shall reach any admin screen or admin API, and every admin action shall be checked on the server | Email, password | Admin dashboard, or refusal for non-admin accounts | M | A |
| FR-12-02 | The system shall let an admin create, update, delete (archive) and restore places and their heritage records in English and Urdu, with sources. A new or edited heritage record shall be **Pending Verification** until a **different** admin verifies it (TD-20); the verifying admin may also reject it with a reason. Only verified records shall be shown to users, the AI Camera and the chatbot; while an edit is pending, the previous verified version stays visible | Place and heritage forms; verify/reject | Stored record with its verification status | M | A |
| FR-12-03 | The system shall let an admin create, update and delete restaurants, activities, rentals, accommodation, tour packages and the cost data used for estimates (transport fares, food cost per day, entry fees) | Forms | Stored records | M | A |
| FR-12-04 | The system shall let an admin create, update and delete guide videos (title, link, destination/place) and safety and emergency entries per destination | Forms | Stored records | S | A |
| FR-12-05 | The system shall let an admin hide and restore reviews, and activate or block user accounts; a blocked user shall not be able to log in | Review or user; action | Updated review visibility or account status | S | A |
| FR-12-06 | The system shall let an admin upload reference images for each supported landmark (for model training and testing) and start a rebuild of the chatbot knowledge index from published and verified records. If the rebuild fails, the previous index shall stay active and the error shall be shown | Images; rebuild command | Stored images; rebuilt index or error | S | A |

The Admin console is not available in the mobile app (TD-04). Admin create, update, delete and verify actions are logged with the admin and the time (NFR-05).

### 2.3.14 Summary of functional requirements

| Module | FRs | Must | Should | Could | Platform |
|---|---|---|---|---|---|
| MOD-01 | 5 | 3 | 2 | 0 | B |
| MOD-02 | 4 | 4 | 0 | 0 | B |
| MOD-03 | 4 | 3 | 1 | 0 | B |
| MOD-04 | 4 | 3 | 1 | 0 | B |
| MOD-05 | 4 | 2 | 2 | 0 | B |
| MOD-06 | 3 | 2 | 1 | 0 | B |
| MOD-07 | 5 | 4 | 1 | 0 | B |
| MOD-08 | 4 | 2 | 1 | 1 | B |
| MOD-09 | 2 | 1 | 1 | 0 | B |
| MOD-10 | 4 | 1 | 3 | 0 | B |
| MOD-11 | 3 | 2 | 1 | 0 | B |
| MOD-12 | 6 | 3 | 3 | 0 | A |
| **Total** | **48** | **30** | **17** | **1** | |

---

## 2.4 External Interface Requirements

### 2.4.1 User interfaces

**Common to both clients**

| # | Requirement |
|---|---|
| UI-1 | Both clients shall use the same colours, type scale, icons and terms (shared design tokens), so a user moving between web and mobile recognizes every screen |
| UI-2 | Every screen shall be available in English (left-to-right) and Urdu (right-to-left, Noto Nastaliq Urdu font). Switching the language shall not need a restart or a new login (FR-11-03) |
| UI-3 | Errors shall be shown next to the field or as a short message that says what to do next. Network and AI failures shall show a friendly "try again" message, never a technical error (NFR-06) |
| UI-4 | Loading states shall use skeleton placeholders or progress indicators; any wait longer than 1 s shall show progress |
| UI-5 | Destructive actions (delete trip, delete account, delete expense, archive record) shall ask for confirmation |
| UI-6 | Text and controls shall meet WCAG 2.1 AA colour contrast; images shall have text alternatives (NFR-03) |
| UI-7 | Every map shall show the attribution "© OpenStreetMap contributors" (C-10) |

**Web application.** A responsive layout from 360 px to 1920 px. The main navigation is in the header: Home, Explore, Plan a Trip, Map, AI Camera, Chat, and the EN/UR toggle and account menu. Planning screens use a two-pane layout (itinerary or list beside the map) on wide screens. The full set of pages is given in the web site map (Chapter 4 §4.10.2) and the wireframes W-1 to W-4. All functions shall be usable with the keyboard.

**Mobile application.** A bottom tab bar with Home, Explore, AI Camera (centre button), Trips and Profile, following the navigation map in Chapter 4 §4.10.3 and the wireframes M-1 to M-4. Touch targets shall be at least 44 × 44 points; primary actions shall be within thumb reach; the app shall respect the system font size and screen readers (TalkBack/VoiceOver). Permission requests for the camera and location shall explain why they are needed, and only when the feature is first used.

**Admin console.** Web pages under `/admin`, for screens 1280 px or wider. Data tables with search, sort and pagination; create/edit forms with side-by-side English and Urdu fields; a verification queue that shows pending heritage records, their submitter and their sources; a review-moderation list; user management; landmark image upload; a "Rebuild knowledge index" action with its status.

### 2.4.2 Hardware interfaces

| Hardware | Platform | Requirement |
|---|---|---|
| Camera | Mobile | The app shall use the device camera through Expo Camera to capture landmark photos (FR-07-01). Images shall be resized on the device to at most 1024 px on the long side before upload |
| Webcam | Web | The browser shall use the webcam through the MediaDevices API (`getUserMedia`) where the user allows it; otherwise file upload is used |
| GPS / location | Mobile | The app shall use the device location through Expo Location, with the user's permission, for nearby search and the live position on routes (FR-06-02, FR-06-03). Location shall be read only while these screens are open |
| Browser location | Web | The web app shall use the Geolocation API when allowed; otherwise the user chooses a point or city |
| Phone dialler | Mobile | One-tap calling of safety numbers shall open the device dialler with the number filled in (FR-11-01); the call is never placed automatically |
| Server | – | No special hardware. The AI service runs on CPU; a GPU is optional (Chapter 4 §4.3) |

### 2.4.3 Software interfaces

| Interface | Direction | Purpose | Requirement |
|---|---|---|---|
| Backend REST API (`/api/v1`) | Web and mobile clients ↔ backend | All data and functions | Both clients shall use only this API, with the shared TypeScript client generated from its OpenAPI description (NFR-09) |
| ACT-6 AI Services (internal) | Backend ↔ AI service | Landmark recognition (Hugging Face/PyTorch), chatbot (LangGraph-style agent, multilingual embeddings, FAISS, open-source LLM), recommendations (scikit-learn) | Reachable only from the backend on the internal network; returns results as JSON; models are open source (TD-07, TD-15, TD-16) |
| PostgreSQL 16 + PostGIS 3 | Backend ↔ database | Persistent data and spatial queries (nearby, distances) | Accessed only by the backend; not exposed to the Internet |
| Redis 7 | Backend ↔ cache | Cache, rate-limit counters, cached weather and routes | Internal only |
| ACT-4 Map Service: OpenStreetMap tiles | Clients → tile server | Map display (MapLibre GL JS / MapLibre React Native) | Free tile source within its usage policy, with attribution (C-10) |
| ACT-4 Map Service: OSRM routing | Backend → OSRM | Routes, distances and travel times (FR-06-03) | Called only by the backend; routes cached for 24 hours (TD-13, approved by the supervisor) |
| ACT-5 Weather Service: Open-Meteo | Backend → Open-Meteo | Current weather and 5-day forecast (FR-11-02) | No API key; called only by the backend; cached for 30 minutes (TD-13, approved by the supervisor) |
| Email (SMTP) service | Backend → SMTP server | Password-reset emails (FR-01-03) | Free-tier SMTP over TLS; credentials kept in server environment variables |
| Video hosting | Clients → video host | Guide videos (FR-10-01) | Videos are linked or embedded from a free host (e.g. YouTube embed) or served from the media volume |

Every external service is optional for the rest of the system: if one is unavailable, only the feature that needs it is affected (NFR-06).

### 2.4.4 Communications interfaces

| # | Requirement |
|---|---|
| CI-1 | All client–server communication shall use **HTTPS** (TLS 1.2 or later). HTTP requests shall be redirected to HTTPS |
| CI-2 | The API shall be **RESTful**, versioned (`/api/v1`) and exchange **JSON in UTF-8**; images shall be sent as `multipart/form-data` |
| CI-3 | Authentication shall use JWT: a bearer token in the `Authorization` header on mobile; httpOnly secure cookies with a CSRF token on the web (TD-05) |
| CI-4 | The client shall send the language in the `Accept-Language` header (`en` or `ur`); the API shall return content in that language with an English fallback (TD-14) |
| CI-5 | Errors shall use standard HTTP status codes with a JSON body `{error: {code, message}}`, and the client shall show the message in the user's language |
| CI-6 | Lists shall be paginated (default 20, maximum 100 items per page) |
| CI-7 | The API shall limit request rates (for example 5 login attempts per minute, 10 AI Camera and 20 chat requests per minute per user or, for guests, per IP) and answer HTTP 429 when a limit is exceeded |
| CI-8 | Uploads shall be limited to 5 MB per request |

---

## 2.5 Non-Functional Requirements

Each non-functional requirement has a measurable **fit criterion** and a **verification** method, so it can be accepted or rejected in testing. "Typical conditions" are defined in §2.1.3.

### 2.5.1 Requirements with fit criteria

| ID | Category | Requirement | Fit criterion (measurable) | Verification |
|---|---|---|---|---|
| NFR-01 | Performance | The system shall respond quickly enough for interactive use on both platforms | Under typical conditions, 95 % of ordinary pages and API calls complete within **3 s**; AI Camera results within **10 s** from upload to result; first chatbot response within **8 s**; itinerary generation within **10 s** for a trip of up to 7 days | Load test with 50 simulated users (e.g. Locust/k6) on the demo VM; timings from the app on a mid-range Android phone over 4G |
| NFR-02 | Security | User accounts, tokens and data shall be protected | Passwords stored only as Argon2id (or bcrypt) hashes; JWT access tokens expire after 15 min and refresh tokens after 7 days, with rotation; all traffic over HTTPS; every admin endpoint refuses non-admin tokens (HTTP 403); no user can read another user's private records; login limited to 5 attempts per minute | Security test cases per endpoint (role and ownership checks), OWASP ZAP baseline scan with no high-risk findings, inspection of the database for plain-text passwords |
| NFR-03 | Usability | A first-time user shall be able to use the main features without training, on either platform | In a usability test with at least 5 new users per platform, **≥ 80 %** complete "create a trip and generate an itinerary" without help within **5 min**, and "recognize a landmark" within **2 min**; web layout works from 360 px to 1920 px; mobile touch targets ≥ 44 × 44 pt; WCAG 2.1 AA contrast | Moderated usability test with task timing; responsive checks in browser developer tools; accessibility checker (e.g. Lighthouse ≥ 90 accessibility score) |
| NFR-04 | Localization | The system shall fully support English and Urdu | **100 %** of interface strings exist in both `en` and `ur`; Urdu screens use a right-to-left layout with no clipped or mirrored-wrong elements; all verified heritage records have Urdu text before publication; the chatbot answers in the language of the question | Automated check that both string files have the same keys; manual review of every screen in Urdu on web and mobile; chatbot test set of ≥ 20 Urdu questions |
| NFR-05 | Reliability of information | Heritage and historical facts shall come only from verified records; the AI shall not invent facts | **0** heritage facts shown that are not in a verified record; every heritage record has a source and a second-admin verification (TD-20); in a test set of ≥ 30 chatbot questions, **≥ 90 %** of answers contain only facts present in the retrieved records, and questions with no data receive a "not available" reply; recognition accepts a wrong landmark in **< 5 %** of test photos | Review of recognition and chatbot outputs against the database; landmark test split and "other building" photos (Chapter 4 §4.8.1); audit of heritage records |
| NFR-06 | Availability | The system shall be available during evaluation and fail gracefully | **≥ 99 %** uptime during the evaluation period (excluding announced maintenance); when the AI service or an external API is down, the rest of the system keeps working and the user sees a friendly message within the NFR-01 time limit; daily database backup that can be restored | Uptime monitor (e.g. a free health-check service); fault-injection test by stopping the AI, weather and routing services; a restore test of one backup |
| NFR-07 | Scalability | The system shall scale with more users without design changes | The API is stateless (no session data in server memory); a second API container can be added with one configuration change; frequent queries (place lists, weather, routes, repeated chat answers) are cached in Redis; one VM supports at least **50 concurrent users** within NFR-01 | Architecture review; load test with 1 and 2 API containers |
| NFR-08 | Portability / Compatibility | The clients shall run on the stated browsers and devices | All Must FRs pass on the latest two versions of Chrome, Edge, Firefox and Safari, and on at least one physical or emulated device for each of Android 10, the latest Android, iOS 15 and the latest iOS | Compatibility test matrix run before the demo |
| NFR-09 | Maintainability | The system shall be easy to change and extend | Modular code per module (MOD-01..12) in a monorepo (TD-03); web and mobile share TypeScript types and the API client; every endpoint documented in OpenAPI; automated tests cover the business rules of the backend services with **≥ 60 %** line coverage; linting passes in CI | Code review; CI report (tests, coverage, lint); OpenAPI page reviewed against the endpoint list |
| NFR-10 | Privacy | Users' photos and personal data shall be protected | AI Camera photos are not stored unless the user opts in, and stored photos have location (EXIF) data removed; only name, email, age, interests and language are collected; no personal data is shared with third parties or sent to external services; a user can delete the account and all personal records | Inspection of storage after recognition with and without consent; review of external requests (only coordinates or city names go to routing/weather); account-deletion test |
| NFR-11 | Cost constraint | The system shall be built and run at near-zero cost | All libraries and models are open source; external services are free or free-tier (OpenStreetMap, OSRM, Open-Meteo, free SMTP); hosting on student credits or free tiers; **no paid commercial API** is called | Review of the dependency list and of the services in the deployment configuration |

### 2.5.2 Safety requirements

- Safety and emergency numbers (FR-11-01) shall be entered and verified by an admin, and they shall be cached on the mobile device so that they can be seen without a signal.
- The system shall not place a call or send a message automatically; the user always confirms in the device dialler.
- Weather and routes are informational. The app shall state that travel times and weather are estimates.

### 2.5.3 Software quality attributes (summary)

| Attribute | Covered by |
|---|---|
| Correctness | FR acceptance tests (§2.3); NFR-05 |
| Reliability | NFR-05, NFR-06 |
| Efficiency | NFR-01, NFR-07 |
| Usability and accessibility | NFR-03, NFR-04, UI-1..UI-7 |
| Security and privacy | NFR-02, NFR-10 |
| Maintainability and portability | NFR-08, NFR-09 |
| Affordability | NFR-11 |

### 2.5.4 Business rules

| # | Rule | Related |
|---|---|---|
| BR-1 | All costs and budgets are in Pakistani rupees (PKR) and are estimates, not quotes | FR-04-01, FR-05-01..04 |
| BR-2 | A booking record is a note; no money changes hands through the system | FR-10-04 |
| BR-3 | Only verified heritage records are shown; a record is verified by an admin other than the one who submitted or last edited it | FR-12-02, TD-20 |
| BR-4 | A user can have at most one review per place or service; hidden reviews do not count in averages | FR-10-02, FR-10-03, FR-12-05 |
| BR-5 | Guests can use the AI Camera and the chatbot, but nothing is saved for them | FR-01-05, TD-19 |
| BR-6 | Trips, budgets, expenses, favorites, bookings and histories belong to one user and are never visible to other users or to admins through the console | R-3 |

---

## 2.6 Traceability Matrix

### 2.6.1 Objectives → functional requirements

The matrix maps each functional requirement to the proposal objectives it serves (registry §5, column OBJ). ● = the FR directly serves the objective.

**OBJ → FR traceability**

| FR | Requirement (short) | Pri. | OBJ-1 | OBJ-2 | OBJ-3 | OBJ-4 | OBJ-5 |
|---|---|---|---|---|---|---|---|
| FR-01-01 | Register an account (name, email, password, age, travel interests) | M |  | ● |  |  |  |
| FR-01-02 | Log in and log out with the shared account on web and mobile | M |  |  |  |  |  |
| FR-01-03 | Reset a forgotten password through email | S |  |  |  |  |  |
| FR-01-04 | View and update profile, interests and preferred language (EN/UR) | M |  | ● |  | ● |  |
| FR-01-05 | Browse public tourism information as a guest without logging in | S |  |  |  |  | ● |
| FR-02-01 | Search destinations and places by keyword | M |  |  |  |  | ● |
| FR-02-02 | Filter places by interest/category and city | M |  |  |  |  | ● |
| FR-02-03 | View place details (description, images, location, timings, estimated entry cost) | M |  |  |  |  | ● |
| FR-02-04 | Save and remove favorite places | M |  |  |  |  |  |
| FR-03-01 | Create a trip (destination, dates/duration, budget, interests) | M |  | ● |  |  |  |
| FR-03-02 | Automatically generate a day-by-day itinerary | M |  | ● |  |  |  |
| FR-03-03 | Edit an itinerary (add, remove, reorder stops) | S |  | ● |  |  |  |
| FR-03-04 | View, save and delete planned trips ("My Trips") | M |  | ● |  |  |  |
| FR-04-01 | Estimate trip cost by category (transport, accommodation, food, activities) | M | ● |  |  |  |  |
| FR-04-02 | Set a budget for a trip | M | ● |  |  |  |  |
| FR-04-03 | Record expenses and track spending against the budget, with an overspend alert | M | ● |  |  |  |  |
| FR-04-04 | Generate budget-based travel packages / options | S | ● |  |  |  |  |
| FR-05-01 | Browse restaurants, cafés and local food at a destination | M |  |  |  |  | ● |
| FR-05-02 | Browse fun activities at a destination | M |  |  |  |  | ● |
| FR-05-03 | View vehicle rental options (type, estimated price, contact) | S | ● |  |  |  |  |
| FR-05-04 | View tour packages (details and estimated price) | S | ● |  |  |  |  |
| FR-06-01 | Show places and services on an interactive map | M |  |  |  |  | ● |
| FR-06-02 | Show nearby places, restaurants and activities based on location (device GPS on mobile, browser location or chosen point on web) | M |  |  |  |  | ● |
| FR-06-03 | Show the route between the user and a place, or between itinerary stops | S |  | ● |  |  |  |
| FR-07-01 | Capture a photo (native camera on mobile, webcam on web) or upload an image | M |  |  | ● |  |  |
| FR-07-02 | Identify a supported landmark and return a confidence score | M |  |  | ● |  |  |
| FR-07-03 | Show verified heritage information (name, location, history, significance, key facts) from the database | M |  |  | ● |  |  |
| FR-07-04 | Clearly inform the user when the image is not recognized or the landmark is unsupported | M |  |  | ● |  |  |
| FR-07-05 | Open the place details and map from a recognition result | S |  |  | ● |  |  |
| FR-08-01 | Ask travel questions to the chatbot in natural language (English/Urdu) | M |  |  |  | ● |  |
| FR-08-02 | Chatbot answers grounded in the system's tourism database (RAG), not invented facts | M |  |  |  |  | ● |
| FR-08-03 | Chatbot helps with trip planning using budget, destination, duration and interests | S |  | ● |  |  |  |
| FR-08-04 | Keep chat history for the logged-in user | C |  |  |  |  |  |
| FR-09-01 | Personalized recommendations of places and activities from interests, budget, destination and duration | M |  | ● |  |  |  |
| FR-09-02 | Show recommendations on the home/dashboard screen | S |  | ● |  |  |  |
| FR-10-01 | Watch guide videos for destinations and places | S |  |  |  |  | ● |
| FR-10-02 | Rate and review places and services | S |  |  |  |  |  |
| FR-10-03 | View reviews and average ratings | M |  |  |  |  | ● |
| FR-10-04 | Create and view booking records (reservation records only, no real payment) | S | ● |  |  |  |  |
| FR-11-01 | View safety and emergency information for a destination (helplines, hospitals, police) | M |  |  |  |  | ● |
| FR-11-02 | View weather information for a destination | S |  |  |  |  | ● |
| FR-11-03 | Switch the interface and content language between English and Urdu | M |  |  |  | ● |  |
| FR-12-01 | Admin logs in to the Admin console with role-based access | M |  |  |  |  |  |
| FR-12-02 | Admin manages places and heritage records (create, update, delete, verify) | M |  |  | ● |  | ● |
| FR-12-03 | Admin manages restaurants, activities, rentals, tour packages and cost data | M | ● |  |  |  | ● |
| FR-12-04 | Admin manages guide videos and safety information | S |  |  |  |  | ● |
| FR-12-05 | Admin moderates reviews and manages user accounts (activate/block) | S |  |  |  |  |  |
| FR-12-06 | Admin manages landmark reference images and refreshes the chatbot knowledge index | S |  |  | ● |  |  |

**Coverage per objective**

| Objective | FRs | of which Must | FRs |
|---|---|---|---|
| OBJ-1 Smart budget planning | 8 | 4 | FR-04-01..04, FR-05-03, FR-05-04, FR-10-04, FR-12-03 |
| OBJ-2 Personalized itinerary | 10 | 6 | FR-01-01, FR-01-04, FR-03-01..04, FR-06-03, FR-08-03, FR-09-01, FR-09-02 |
| OBJ-3 AI heritage recognition with verified information | 7 | 5 | FR-07-01..05, FR-12-02, FR-12-06 |
| OBJ-4 English and Urdu | 3 | 3 | FR-01-04, FR-08-01, FR-11-03 (and NFR-04, which applies to every screen) |
| OBJ-5 Essential travel information | 16 | 12 | FR-01-05, FR-02-01..03, FR-05-01, FR-05-02, FR-06-01, FR-06-02, FR-08-02, FR-10-01, FR-10-03, FR-11-01, FR-11-02, FR-12-02..04 |

Every objective is served by at least three FRs, and every objective has at least three **Must** FRs, so each objective is met even if all *Should* and *Could* requirements are delayed.

### 2.6.2 Enabling requirements

Seven FRs do not serve one objective directly. They come from the scope statements of the proposal and Chapter 1 needs, and the objectives depend on them:

| FR | Why it is needed | Need (Ch1) | Enables |
|---|---|---|---|
| FR-01-02 | One account on web and mobile; personal data needs a signed-in user | N8 | OBJ-1, OBJ-2 (saved trips and budgets) |
| FR-01-03 | Users who forget their password must not lose their trips | N8 | OBJ-1, OBJ-2 |
| FR-02-04 | Keep places of interest for later planning | N10 | OBJ-2 |
| FR-08-04 | Return to earlier chatbot answers | N5 | OBJ-2, OBJ-5 |
| FR-10-02 | Reviews written by users feed the ratings that others read (FR-10-03) and the recommendation score | N9 | OBJ-5, OBJ-2 |
| FR-12-01 | Only admins may change verified content | N11 | OBJ-3, OBJ-5 |
| FR-12-05 | Keep reviews appropriate and block misuse | N11 | OBJ-5 |

### 2.6.3 Non-functional requirements → objectives

| NFR | OBJ-1 | OBJ-2 | OBJ-3 | OBJ-4 | OBJ-5 | Main reason |
|---|---|---|---|---|---|---|
| NFR-01 Performance | ● | ● | ● | | ● | Interactive planning and on-site AI results |
| NFR-02 Security | ● | ● | | | | Protects personal trips and budgets |
| NFR-03 Usability | ● | ● | ● | ● | ● | All objectives assume untrained users |
| NFR-04 Localization | | | | ● | | Urdu support is the objective itself |
| NFR-05 Reliability of information | | | ● | | ● | Verified heritage and grounded answers |
| NFR-06 Availability | | | ● | | ● | Information must be reachable during trips |
| NFR-07 Scalability | | | | | | Constraint on the solution (supports all) |
| NFR-08 Compatibility | | | | | | Constraint on the solution (supports all) |
| NFR-09 Maintainability | | | | | | Constraint on the solution (supports all) |
| NFR-10 Privacy | | | ● | | | AI Camera photos |
| NFR-11 Cost | | | | | | Proposal constraint (supports all) |

### 2.6.4 Changes from the Chapter 1 baseline and impact on Chapter 3

No requirement was added, removed or renumbered, and no priority or platform changed: the 48 FRs and 11 NFRs of registry §5–§6 are now **final**. The following details were made precise in this chapter. None of them needs a new use case; they are listed so that Chapter 3 (§3.8) can be re-checked.

| FR | Detail made precise | Ch3 / Ch4 impact |
|---|---|---|
| FR-01-01 | Preferred language at registration; password rule; age 10–120 | UC-01 already asks for the language; validation as in Ch4 §4.9.1 |
| FR-01-04 | The user can delete their account (data deleted with it) | Add "delete account" to the brief description of UC-04; Ch4 §4.9.3 already designs the cascade |
| FR-03-01 | Origin city, number of travellers (1–20), duration 1–30 days | UC-09 step 2 can list origin and travellers; already in the Ch4 payload (§4.7.3) |
| FR-04-03 | Alert threshold 90 % by default (50–100 %) as well as overspend | UC-13 extension 6a; matches `budget.alert_threshold` in Ch4 |
| FR-06-02 | Default radius 5 km, adjustable 1–25 km | UC-16 "default radius" |
| FR-08-04 | The user can delete chat sessions | UC-20 brief description |
| FR-12-02 | Archived records can be restored; reject with a reason | Already in UC-30 (extensions 3a, 6a) |

---

## 2.7 Summary

This chapter specified the requirements of Ghoomo Hamary Sang in the IEEE 830 structure. §2.1 defined the purpose, scope and terms. §2.2 described the product context (Figure 2.1), its twelve modules, its three user classes, its operating environment on the web (current browsers) and on mobile (Android 10+, iOS 15+), twelve design constraints and eight assumptions. §2.3 stated the **48 functional requirements** (30 Must, 17 Should, 1 Could) as testable "shall" statements, with inputs, outputs and the differences between the web and mobile apps. §2.4 specified the user, hardware, software and communications interfaces. §2.5 gave the **11 non-functional requirements** measurable fit criteria and verification methods, plus safety requirements and business rules. §2.6 traced every FR to the proposal objectives; every objective is covered by Must requirements. The registry baseline is now final and is handed to Chapter 3 for the FR → UC re-check and to Chapter 4, whose design already satisfies these statements.

**Decided since version 1.0:** reviews are shown at once and an admin can hide them (TD-22, OQ-08); the supervisor approved Open-Meteo and OSRM (TD-13, OQ-04).

**Open items:** OQ-01 (remap to the university's SRS sample, if provided) and OQ-03 (survey results may change priorities). The landmark list was confirmed by the team (TD-21, OQ-02).
