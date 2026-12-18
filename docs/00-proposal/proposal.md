# Project Proposal

## Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition

> **Source:** This is a faithful Markdown conversion of the approved proposal (`ghoomo hamary sang fyp .docx`). The original wording is kept, apart from minor grammar and spelling fixes. Section P.11, the *Platform Addendum*, is new: it records the team's decision to deliver the system as both a **Web Application** and a **Mobile Application** (see TD-01 in `docs/shared/technical-decisions.md`).

---

### P.1 Introduction

Tourism is a major part of travel and leisure, and traveling or taking a holiday can greatly benefit a person's quality of life. Yet organizing or planning a trip can be tiresome. Users have to look up many different things on their own, often on different sites. A traveler may need to locate tourist spots, historical sites, restaurants, cafés, local food, activities, transport, rental services, tour packages, and an estimate of the overall cost of the trip. For students and travelers on a tight budget, fitting all of this within a fixed amount is even harder.

Our proposed project, **"AI Tourism and Travel Planning System with AI Heritage Recognition"**, is a platform that gathers all these travel features in one place. Users will be able to:
- register an account and provide basic details such as age and travel interests;
- search for destinations and read their details;
- plan a trip, set a budget and track spending;
- find restaurants and cafés, discover fun activities, and check vehicle rental options.

The system will also provide an **AI Camera**. When a user captures or uploads a photo of a supported historical or tourist site, the system will try to identify it and show details such as its name, location, historical background and key facts. This historical content comes from the project's own prepared and verified database, so the AI is not left to invent historical facts.

An **AI tourism chatbot** will help users with common travel questions and planning. The system will also offer **personalized suggestions** based on the user's budget, destination, trip duration and interests. It will include a map, guide videos, booking records, reviews and ratings.

The core purpose of the project is to simplify tourism planning by bringing essential travel information and planning tools together in one easy-to-use system.

### P.2 Related Work

- **AI-Based Itinerary and Route Optimization** describes an intelligent itinerary planning system. It combines automatic itinerary generation with multi-constraint budget filtering to reduce the planning effort for travelers (Pawar et al., 2026).
- **Multi-Agent Tourism Frameworks** proposes an AI-driven multi-agent approach. Specialized tasks such as destination recommendation, cost estimation and personalized trip planning are handled together within one architecture (Murali and P., 2026).
- **Intelligent Mobile and Web Tourist Guides** describes an intelligent mobile tourist guide for e-tourism. It brings mapping, location-based points of interest and user preferences onto one platform, which makes travel discovery smoother (Smirnov et al., 2015).
- **AI-driven smart tourism systems** for automated digital itinerary planning were studied. The study stresses how intelligent travel applications improve tourist decision-making, user engagement and personalized travel experiences (Chakraborty and Biswal, 2026).
- **Multi-Dimensional Perceptual Recognition** of tourist destinations combined deep learning models with geographic information systems. The resulting frameworks support efficient spatial analysis and retrieval of heritage information (Zhang et al., 2025).

Several existing applications and websites already offer separate tourism and travel services:

- **Layla** is an international AI travel agent built around a conversational chatbot. The chatbot gathers the user's destination, dates, budget and interests, and the app combines recommendations, maps, hotels, activities and travel information. We adopted this chatbot concept in our app. (Jeremy Jauncey, Saad Saeed, in Barline 2026)
- **Mindtrip** is an AI-powered travel platform that helps users plan and organize trips around their interests and preferences. Through conversational AI it offers personalized suggestions for places, activities and attractions. It also provides itineraries, interactive maps, reviews and trip-organization tools, so travel planning can be done in one place. (Andy Moss, 2024)

### P.3 Problem Description

Travelers usually rely on several platforms for different parts of a trip: one app for tourist places, another for restaurants, another for maps, and yet another for trip planning. Working out how much money transport, food, activities, tickets and other expenses will need is also difficult, because each cost has to be looked up separately.

A further problem arises when a traveler visits a historical site they are not familiar with. They may not know its name or history and must search for it separately. A simple system is needed in which a user can upload a photo of a supported place and get related information from a prepared tourism and heritage database.

The proposed system solves these problems with a single tourism platform. It offers search, user accounts, budget planning and tracking, trip planning, place information, restaurants and cafés, activities, rentals, tour packages, maps, AI chatbot support, personalized recommendations, and an AI Camera for selected tourist and historical places.

### P.4 Aims and Objectives

**Aim:** To build an AI-powered smart tourism and travel planning system. It helps users explore destinations, plan personalized trips within their budget, and recognize unfamiliar places from photographs, while supplying reliable historical and tourism information.

**Objectives:**

| ID | Objective |
|---|---|
| OBJ-1 | Build a smart budget-planning system that calculates and manages estimated costs for transport, accommodation, food and activities, and generates optimized travel packages based on the user's budget. |
| OBJ-2 | Create a personalized day-by-day schedule based on the chosen destination, available time, budget and travel preferences. |
| OBJ-3 | Offer an AI-based photo recognition feature that lets users take or upload a picture of a landmark or place. The system identifies the place and shows its historical and cultural information, including its history, significance, location and other relevant facts. |
| OBJ-4 | Offer tourism information in English and Urdu, so the system is easier to understand for local users. |
| OBJ-5 | Provide essential travel information such as attractions, activities, estimated costs, and relevant safety and emergency details. |

### P.5 Domain of the Project

This project falls under Artificial Intelligence, Smart Tourism, Web and Mobile Application Development, Computer Vision, GIS, and Travel Budget Optimization. AI is used for place and image identification, the chatbot, personalized recommendations and trip planning. Web and mobile development, maps and databases power the core tourism platform.

### P.6 Project Scope

**In Scope**

The system will let users:
- register, log in and manage their profiles;
- get information about tourist and historical places, and search and filter them by interest;
- use an AI camera on selected landmarks to get useful details;
- manage their travel budget and track their expenses;
- plan trips according to their interests and budget;
- view maps, nearby places, restaurants, cafés and fun activities;
- ask an AI tourism chatbot questions and get travel recommendations;
- watch guide videos and save favorite places for later.

**Out of Scope**

- Real-time availability for all travel services.
- Online payments with real money.
- Recognition of every historical place in the world. The AI camera works only with selected landmarks.
- Acting as a professional travel agent.
- Costly commercial APIs.

### P.7 Methodology

![Figure P-1: Methodology flowchart of the proposed AI-based smart tourism platform](assets/methodology-flowchart.jpeg)

1. **Problem Identification & Requirements Analysis:** identify user needs and pain points (trip planning, budget issues, lack of local information); research existing tourism apps and their limitations; define the objectives and scope; gather functional and non-functional requirements.
2. **Planning & Design:** design the system architecture; create UI/UX wireframes and mockups; plan the database structure; define modules and features.
3. **Development:** frontend (UI/UX); backend (APIs, logic); database integration; AI and recommendation engine; maps, weather and third-party APIs (OpenStreetMap, weather, etc.).
4. **Testing & Validation:** unit testing; integration testing; usability testing with real users; bug fixing and performance testing; security and data privacy checks.
5. **Deployment:** prepare the production environment; deploy the backend and frontend; configure the database and APIs; publish on the selected platforms (web, Android/iOS).
6. **Evaluation & Feedback:** collect user feedback (beta testing); analyze performance and usability; identify improvements; make final adjustments.
7. **Final Documentation & Presentation:** technical documentation, user manual, project report, presentation slides and demo.

### P.8 Technology Stack

| Layer | Technology |
|---|---|
| Web frontend | Next.js, TypeScript, Tailwind CSS |
| Mobile frontend *(added, TD-02)* | React Native (Expo), TypeScript |
| Backend | Python, FastAPI |
| Database | PostgreSQL, PostGIS |
| Caching | Redis |
| Maps | OpenStreetMap, MapLibre GL (web) / MapLibre React Native (mobile) |
| AI agent orchestration | LangGraph-style framework |
| Deep learning & NLP | Hugging Face Transformers, PyTorch |
| Machine learning | Scikit-learn, Pandas, NumPy |
| AI information retrieval (RAG) | Embeddings, FAISS vector search |
| Hosting & deployment | Docker, Docker Compose, AWS / GCP |
| Development tools | Visual Studio Code, Jupyter Notebook |
| Version control | Git, GitHub |

### P.9 Milestones (Gantt Chart)

![Figure P-2: Gantt chart of the project milestones (M1–M7)](assets/gantt-chart.jpeg)

| # | Task | Months |
|---|---|---|
| 1 | Requirement Analysis & Proposal | M1 |
| 2 | Related Work & Data Collection | M1–M2 |
| 3 | UI/UX & Database Design | M2 |
| 4 | Login, User Profile & Admin Module | M2–M3 |
| 5 | Core Tourism & Search Modules | M3–M4 |
| 6 | Budget & Trip Planner | M4–M5 |
| 7 | Maps, Rentals, Packages & Booking | M4–M5 |
| 8 | AI Camera / Landmark Recognition | M5–M6 |
| 9 | Chatbot & Recommendations | M6 |
| 10 | Integration & Testing | M6–M7 |
| 11 | Documentation, Evaluation & Final Demo | M7 |

> Mobile-app work runs alongside tasks 4–9, on top of the same backend. See P.11.

### P.10 Team

| Student | Deliverable-I responsibility |
|---|---|
| Iqra Kiran | Chapter 1: Gathering & Analyzing Information |
| Atiqa | Chapter 2: Software Requirement Specification |
| Samreen | Chapter 3: Analysis |
| Mariyam | Chapter 4: Design |

### P.11 Platform Addendum: Web and Mobile Applications

The system will be delivered as **two client applications built on one shared platform**:

| | Web Application | Mobile Application |
|---|---|---|
| Users | Desktop and laptop browser users (also responsive on tablets) | Android and iOS smartphone users |
| Technology | Next.js + TypeScript + Tailwind CSS | React Native (Expo) + TypeScript |
| Features | All tourist features plus the **Admin console** (content and heritage-data management) | All tourist features, optimized for travelling: native **camera capture** for the AI Camera, **device GPS** for nearby places, touch-first navigation |
| Shared | One FastAPI REST backend (`/api/v1`), one PostgreSQL/PostGIS database, one authentication system (JWT), and the same AI services (landmark recognition, chatbot, recommendations), Redis cache and FAISS index | |

This addendum does **not** add new tourism features. It changes only *how* the features in P.4 and P.6 are delivered. The original methodology already listed "Mobile/Responsive Web" under deployment and "Android/iOS or web" as publishing targets, and the addendum follows from that.
