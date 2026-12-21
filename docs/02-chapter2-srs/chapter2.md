# Chapter 2: Software Requirement Specification

> **Prepared by:** Atiqa (Student 2) · **Reviewed by:** Samreen (Student 3)
> **Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
> **Platforms covered:** Web Application, Mobile Application (Android/iOS) and the web-only Admin console, on one shared backend
> **Template:** IEEE Std 830-1998 (TD-10). It can be remapped to the university's SRS sample when that is provided (OQ-01).

**Revision history**

| Version | Date | Author | Change |
|---|---|---|---|
| 1.0 | 2026-12-21 | Atiqa | First complete SRS: formalizes the Chapter 1 baseline (48 FRs, 11 NFRs) for both platforms; aligned with Chapter 3 use cases and Chapter 4 design decisions |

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
| C-8 | The AI Camera supports only a defined list of landmarks (15–25 suggested) | TD-08; OQ-02 |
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
| D-2 | The list of destinations and supported landmarks is confirmed (OQ-02) | The landmark dataset and model cannot be finalized (FR-07-02) |
| D-3 | The supervisor approves Open-Meteo for weather and OSRM for routing (OQ-04, TD-13) | Another free service must be chosen; FR-06-03 and FR-11-02 keep the same behaviour |
| D-4 | Free GPU time (Colab/Kaggle) is enough to fine-tune the recognition model | Use the smaller EfficientNet-B0 fallback (TD-15) |
| D-5 | A free SMTP service is available for password-reset emails | FR-01-03 (Should) is delayed; admins can reset accounts manually |
| D-6 | Users have an Internet connection while using the system | Only cached mobile content is visible offline |
| D-7 | The survey and interviews (OQ-03) confirm the priorities derived in Chapter 1 | Priorities in §2.3 may be changed through the registry; IDs stay the same |
| D-8 | A small open-source language model gives acceptable answers in Urdu on the available hardware (TD-16) | Chatbot answers may be limited to retrieved records shown as a list (Chapter 4 §4.8.2, ground check) |

### 2.2.8 Apportioning of requirements

All requirements marked **M** (Must) are in the first release. **S** (Should) requirements are planned for the first release but can be delayed if the schedule slips; **C** (Could) requirements are delivered only if time allows. Requirements listed as out of scope in §2.1.2 are not planned for any release in this project.
