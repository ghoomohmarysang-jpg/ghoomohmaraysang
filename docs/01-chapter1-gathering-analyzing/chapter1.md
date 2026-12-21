# Chapter 1: Gathering & Analyzing Information

> **Prepared by:** Iqra Kiran (Student 1) · **Reviewed by:** Atiqa (Student 2)
> **Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
> **Platforms covered:** Web Application and Mobile Application (Android/iOS) on one shared backend

---

## 1.1 Introduction

This chapter describes how information about the problem domain was **gathered** and how it was **analyzed** to produce the requirement baseline for the system. The information came from four sources:

1. prospective users (travelers and students), through a questionnaire and interviews;
2. domain informants (a tour operator and a local guide), through interviews;
3. existing tourism and travel applications, through structured observation;
4. published research on AI-based tourism systems, through literature review.

The analysis turns the gathered information into a set of user needs. These needs are mapped to the system modules (MOD-01 to MOD-12) and to a baseline of functional and non-functional requirements (FR/NFR). Chapter 2 (Software Requirement Specification) formalizes that baseline. The chapter also explains why the system is delivered on **both a web and a mobile platform**, and it assesses the feasibility of the project.

### 1.1.1 Background

Tourism is a growing sector, and digital tools now shape how people discover, plan and experience trips. Planning information is still fragmented, however. A traveler looks for attractions on one website, restaurants on a review app, routes on a map app and costs on blogs or social media, and still has no single estimate of what the whole trip will cost. Many visitors to historical sites also cannot identify the monuments they see or find reliable information about them on the spot.

Advances in **computer vision** (image classification with deep neural networks), **conversational AI** (chatbots grounded in a knowledge base), **recommender systems** and **open-source GIS** (OpenStreetMap, PostGIS) now make it practical to bring these capabilities together in a single, low-cost system built by a student team.

### 1.1.2 Purpose of this chapter

- To document the techniques used to gather information and the reasons for choosing them.
- To review related research and existing systems, and to identify their gaps.
- To analyze stakeholder needs and derive a traceable requirement baseline.
- To justify the web + mobile platform approach.
- To establish technical, operational, economic, schedule and legal feasibility.

---

## 1.2 Problem Statement

Travelers usually need several separate platforms to plan one trip: one for tourist places, another for restaurants, another for maps and another for planning. Working out the total cost of transport, accommodation, food, activities and tickets is tiresome and error-prone, especially for students and budget travelers. When travelers reach a historical site they are not familiar with, they often cannot identify the landmark or learn its history without a separate, unreliable search.

**There is no single, easy-to-use system that combines:**
- destination information;
- budget-constrained trip planning;
- expense tracking;
- local services;
- maps;
- AI chat assistance;
- recognition of heritage sites from photos, backed by verified historical information;

**and that is available both on a computer for planning at home and on a phone for use while travelling, in English and Urdu.**

---

## 1.3 Stakeholder Identification and Analysis

A stakeholder is any person or group who affects, or is affected by, the system. Stakeholders were identified through brainstorming within the team and discussion with the supervisor. They are grouped below.

![Figure 1.1: Stakeholder map of Ghoomo Hamary Sang](../diagrams/rendered/ch1-stakeholders.png)

**Table 1.1: Stakeholder analysis**

| Stakeholder | Type | Interest / expectation | Influence | Platform used | Maps to actor |
|---|---|---|---|---|---|
| Domestic tourists | Primary | Discover places, plan trips, know costs, navigate | High | Mobile (on trip), Web (planning) | ACT-1 / ACT-2 |
| Students & budget travelers | Primary | Stay within a fixed budget; cheap food, transport and stays | High | Mostly Mobile | ACT-2 |
| Families & group travelers | Primary | Safe, well-organized day plans; emergency information | Medium | Web + Mobile | ACT-2 |
| Heritage & culture enthusiasts | Primary | Identify monuments; reliable historical facts | Medium | Mobile (AI Camera) | ACT-2 |
| Admin / content managers | Secondary | Maintain accurate, verified places and heritage data | High | Web (Admin console) | ACT-3 |
| Restaurants, rental & tour operators | Secondary | Visibility of their services (listed data only, no integration) | Low | – | – |
| Local guides & tourism offices | Secondary | Source of verified heritage and safety information | Medium | – | – |
| FYP supervisor & evaluators | Key | Correct scope, quality documentation, working demo | High | Web + Mobile demo | – |
| Development team | Key | Achievable scope within 7 months using free tools | High | – | – |

**Outcome:** three system actors are derived: Guest, Registered User and Admin (`ACT-1..3`). There are also three external or internal systems: Map Service, Weather Service and AI Services (`ACT-4..6`). See `docs/shared/requirements-registry.md` §3.

---

## 1.4 Information Gathering Techniques

![Figure 1.2: Information gathering and analysis process](../diagrams/rendered/ch1-info-gathering-process.png)

Four complementary techniques were selected so that the information would cover both **what users want** and **what is technically achievable**.

**Table 1.2: Techniques used**

| # | Technique | Target / source | Purpose | Instrument |
|---|---|---|---|---|
| T1 | Online questionnaire | Travelers, university students, families (target ≥ 30 respondents) | Measure how common the planning problems are, which features users prefer, budget habits, language and device preference | Appendix 1-A |
| T2 | Semi-structured interviews | 3–5 people: frequent travelers, a tour operator, a local guide | Explore pain points in depth; learn how trip costs are estimated; learn which heritage information tourists ask for | Appendix 1-B |
| T3 | Observation of existing systems | Layla, Mindtrip, Google Maps, TripAdvisor, Google Lens | Find good practices to adopt and gaps to fill | Comparison criteria in §1.6 |
| T4 | Literature & document review | 5 research papers cited in the proposal; tourism information sources | Identify proven techniques (itinerary optimization, multi-agent AI, landmark recognition, GIS) | §1.5 |

### 1.4.1 Questionnaire (T1)

**Why:** a questionnaire reaches many respondents quickly and at no cost. It gives quantitative evidence of which features matter most, which helps with prioritization.

**Design:** 18 questions in five sections: (A) demographics, (B) current travel-planning habits, (C) budget, (D) heritage sites and AI features, (E) platform and language preference. Most questions are closed (multiple choice or 5-point Likert scale), with two open questions. The full questionnaire is in **Appendix 1-A**. It will be distributed through Google Forms to university students and travel groups.

### 1.4.2 Interviews (T2)

**Why:** interviews give qualitative depth, the "why" behind the numbers. They also bring in domain experts (a tour operator and a guide), who know how trips are costed and what tourists ask at heritage sites.

**Design:** semi-structured, 15–20 minutes each, either face-to-face or online. Notes are taken with the interviewee's consent. The guide is in **Appendix 1-B**.

### 1.4.3 Observation of existing systems (T3)

**Why:** studying current applications shows which features users already expect and where the gaps are. The proposal names Layla and Mindtrip. Google Maps, TripAdvisor and Google Lens were added because they are the most widely used tools for maps, reviews and image-based place identification. Each system was evaluated against the same twelve criteria (Table 1.4).

### 1.4.4 Literature review (T4)

**Why:** published research shows which AI and GIS techniques have been applied successfully to tourism. This guides the selection of methods for budget-constrained itinerary generation, recommendation, landmark recognition and spatial retrieval.

### 1.4.5 Status of primary data collection

> **Note on data integrity:** The questionnaire and interview instruments are complete and ready to use. **The responses must be collected by the team and recorded in Appendix 1-C.** No survey or interview results are reported in this chapter until real data has been collected (OQ-03). The analysis in §1.7 is based on the problem description in the approved proposal, the literature (§1.5) and the existing-system study (§1.6). The questionnaire results will be used to **validate and re-prioritize** these findings.

---

## 1.5 Literature Review

**Table 1.3: Summary of reviewed literature**

| # | Study | Focus | Key technique | Relevance to our system | Limitation / gap we address |
|---|---|---|---|---|---|
| L1 | Xie et al. (2024): *TravelPlanner: A Benchmark for Real-World Planning with Language Agents* | Itinerary planning under constraints | 1,225 multi-day travel-planning tasks with **explicit constraints such as budget**; even GPT-4 met all constraints in only 0.6 % of tasks | Basis for the Trip Planner (MOD-03) and Budget Planner (MOD-04): budget is a hard constraint, and it is enforced by an explicit budget-fitting algorithm (TD-18) instead of being left to a language model | A research benchmark, not a consumer app; no heritage recognition and no bilingual local support |
| L2 | Liu, Ge & Wang (2025): *Vaiage: A Multi-Agent Solution to Personalized Travel Planning* | Multi-agent AI travel planning | A **graph-structured multi-agent framework** in which LLM agents act as recommenders and sequential planners | Supports our LangGraph-style orchestration, where chatbot, planner and recommender cooperate (MOD-08, MOD-09) | No computer vision, budget tracking or mobile field use |
| L3 | Smirnov et al. (2013): *Intelligent Mobile Tourist Guide* | Mobile and web tourist guide | **Up-to-date information search + location-based points of interest + personalized recommendations** on one platform | Supports delivering features on both web and mobile, and location-based "nearby" (MOD-06) | Predates modern deep-learning recognition and LLM chatbots |
| L4 | Gretzel et al. (2015): *Smart tourism: foundations and developments* | Foundations of smart tourism | Defines **smart tourism** as data- and ICT-driven tourism and lays out its technological and business foundations | Justifies a data-centric platform that personalizes recommendations and day-by-day plans from user data (MOD-03, MOD-09) | Conceptual; does not address budget tracking or the reliability of heritage information |
| L5 | Zhang et al. (2025): *Multi-Dimensional Perceptual Recognition of Tourist Destinations* | Destination and heritage recognition | **Deep learning + GIS** for spatial analysis and retrieval of heritage information | Supports the AI Camera (MOD-07): recognizing a landmark and linking it to geo-referenced heritage records in PostGIS | Research framework; not a consumer application with planning features |

### 1.5.1 Synthesis

1. **Budget-aware itinerary generation** (L1) is an active research problem, and language models alone often break budget limits. Our system therefore enforces the budget with an explicit algorithm, frames personalization as smart tourism (L4), and combines planning with **expense tracking**, so the plan and the real spending stay connected.
2. **Multi-agent / orchestrated AI** (L2) suits tourism, where planning, cost estimation and recommendation are separate but related tasks. We adopt a LangGraph-style agent that calls these services.
3. **Location-aware mobile guides** (L3) improve on-site discovery. This supports a mobile app with GPS-based nearby search, alongside the web app for detailed planning.
4. **Deep learning with GIS for heritage** (L5) makes landmark recognition practical. To keep the information reliable, our system shows facts **only from a verified database** (TD-06). The AI identifies the landmark; it does not write the history.
5. **No single reviewed work combines** budget planning, itinerary generation, expense tracking, a grounded chatbot, landmark recognition, bilingual (English/Urdu) support and both web and mobile clients. This gap defines the contribution of Ghoomo Hamary Sang.

---

## 1.6 Study of Existing Systems

### 1.6.1 Description of existing systems

- **Layla:** a conversational AI travel agent. The user describes the destination, dates, budget and interests in chat, and Layla suggests plans together with maps, hotels and activities. *Adopted idea:* the conversational chatbot for trip planning (as stated in the proposal).
- **Mindtrip:** an AI travel platform that offers personalized suggestions through conversation, together with itineraries, interactive maps, reviews and trip-organization tools. *Adopted idea:* a single place for planning, with maps alongside the itinerary.
- **Google Maps:** a general-purpose map, navigation and local search service with business listings, reviews and photos. *Adopted idea:* nearby search and routes on a map.
- **TripAdvisor:** a review platform for attractions, restaurants and accommodation, with ratings and traveler reviews. *Adopted idea:* reviews and ratings for places and services.
- **Google Lens:** a visual search tool that can recognize many objects and landmarks from photos and link to web search results. *Adopted idea:* photo-based identification of places, but with **verified** content instead of open web results.

### 1.6.2 Comparison

**Table 1.4: Feature comparison of existing systems with the proposed system**
(✔ available · ◐ partial / limited · ✘ not available, based on the publicly available features of each product at the time of writing)

| Criterion | Layla | Mindtrip | Google Maps | TripAdvisor | Google Lens | **Ghoomo Hamary Sang** |
|---|---|---|---|---|---|---|
| Destination & place information | ✔ | ✔ | ✔ | ✔ | ◐ | ✔ |
| AI chatbot for travel questions | ✔ | ✔ | ◐ | ◐ | ✘ | ✔ (RAG, grounded) |
| Day-by-day itinerary generation | ✔ | ✔ | ✘ | ◐ | ✘ | ✔ |
| Trip **budget estimation** by category | ◐ | ◐ | ✘ | ✘ | ✘ | ✔ |
| **Expense tracking** against budget | ✘ | ✘ | ✘ | ✘ | ✘ | ✔ |
| Restaurants, activities, rentals, packages in one place | ◐ | ◐ | ◐ | ◐ | ✘ | ✔ |
| Maps & nearby places | ✔ | ✔ | ✔ | ◐ | ✘ | ✔ |
| Landmark recognition from photo | ✘ | ✘ | ◐ | ✘ | ✔ | ✔ (selected landmarks) |
| Heritage information from a **verified** database | ✘ | ✘ | ✘ | ✘ | ✘ | ✔ |
| Urdu-language tourism content | ✘ | ✘ | ◐ | ◐ | ◐ | ✔ |
| Focus on local (Pakistani) destinations & safety/emergency info | ✘ | ✘ | ◐ | ◐ | ✘ | ✔ |
| Both web and mobile clients | ✔ | ✔ | ✔ | ✔ | ◐ | ✔ |

### 1.6.3 Gap analysis

| Gap | Observed in | How the proposed system closes it | Module |
|---|---|---|---|
| G1: Information spread over several apps | All | One platform for places, services, maps, planning and AI | MOD-02, 05, 06 |
| G2: No end-to-end budget (estimate → plan → track) | All | Category-wise cost estimation, budget-based packages, expense tracking with overspend alerts | MOD-04 |
| G3: Photo recognition linked to unverified web content | Google Lens | Recognition of selected landmarks, with facts shown only from the admin-verified heritage DB | MOD-07, MOD-12 |
| G4: Chatbots may produce invented ("hallucinated") facts | General LLM chat | Retrieval-augmented chatbot grounded in the system's own data | MOD-08 |
| G5: Little Urdu support or local focus | Layla, Mindtrip | English/Urdu interface and content, local destinations, safety and emergency info | MOD-11 |
| G6: Planning tools and on-site tools are separate | – | Web for detailed planning; mobile for camera, GPS and on-the-go tracking; one shared account and data | TD-01 |

---

## 1.7 Analysis of Gathered Information

The information from the proposal's problem description, the literature (§1.5) and the existing-system study (§1.6) was consolidated into **pain points** and then into **user needs**. The interview and questionnaire instruments (Appendix 1-A/B) are designed to confirm or adjust each item; the question numbers shown are the ones that test it.

**Table 1.5: Pain points → user needs**

| Need ID | Pain point (current situation) | User need | Source | Validated by |
|---|---|---|---|---|
| N1 | Travelers search several sites and apps for places, food, activities and transport | One place for all essential travel information | Proposal §P.3; G1 | Q6, Q7 |
| N2 | Total trip cost is hard to estimate; budget travelers overspend | Category-wise cost estimate; set a budget; track expenses; budget-fitting packages | Proposal §P.3, OBJ-1; L1; G2 | Q9–Q11 |
| N3 | Making a day-by-day plan is slow | Automatically generated, editable day-wise itinerary based on interests, time and budget | OBJ-2; L1, L4 | Q8, Q15 |
| N4 | Visitors cannot identify unfamiliar monuments or trust random web information | Identify a landmark from a photo and show verified history | Proposal §P.3, OBJ-3; L5; G3 | Q12, Q13 |
| N5 | Common travel questions need many searches | A chatbot that answers travel questions and helps plan | Proposal §P.1; Layla; L2 | Q14 |
| N6 | Many local users prefer Urdu | Content and interface in English and Urdu | OBJ-4; G5 | Q17 |
| N7 | Tourists lack safety and emergency details for unfamiliar places | Safety and emergency info, plus weather | OBJ-5 | Q16 |
| N8 | Planning happens on a PC; exploring happens on a phone | The same account and data on a web app and a mobile app | TD-01; L3; G6 | Q18 |
| N9 | Choosing between options without feedback from others | Reviews, ratings and guide videos | Proposal §P.1; TripAdvisor | Q7 |
| N10 | Plans and favorites are lost or scattered | Save favorites, trips and booking records in an account | Proposal §P.6 | Q8 |
| N11 | Tourism and heritage data must stay accurate | An admin role to maintain and verify content | Proposal "verified database"; Gantt task 4 | Interview (tour operator/guide) |

![Figure 1.3: Mapping of identified user needs to system modules](../diagrams/rendered/ch1-needs-to-modules.png)

### 1.7.1 Prioritization

Needs were prioritized with **MoSCoW**, using the proposal's objectives as the main criterion (anything directly required by OBJ-1..5 is *Must*). Feasibility within the 7-month plan was the second criterion.

| Priority | Needs |
|---|---|
| Must | N1, N2, N3, N4, N6, N7, N8, N11 |
| Should | N5 (chatbot), N9, N10 |
| Could | Chat history; advanced route optimization (multi-stop optimization beyond the basic routes of FR-06-03; not in the baseline) |
| Won't (this release) | Real payments, real-time availability, recognition of all world landmarks, professional travel-agent services, paid commercial APIs (proposal out-of-scope) |

> The chatbot is listed as *Should*, not *Must*, because the core objectives (OBJ-1..5) can be met without it. It remains fully in scope, as in the proposal.
>
> **Need priority vs requirement priority.** The priorities above are for *needs*. Each functional requirement has its own priority in the registry (§5), finalized in Chapter 2 §2.3.1, and it can be higher than the priority of its need. For example, FR-08-01 and FR-08-02 are *Must* (if the chatbot is delivered, it must accept English/Urdu questions and answer only from verified data), and FR-02-04, FR-03-04 and FR-10-03 are *Must* because *Must* needs (N1, N3) also depend on them.

---

## 1.8 Requirement Baseline (Output of Analysis)

The user needs were converted into **12 modules**, **48 functional requirements** and **11 non-functional requirements**. The complete baseline, with IDs, platform (Web/Mobile/Both/Admin) and priority, is kept in `docs/shared/requirements-registry.md` §4–§6, which is the single source for all chapters. The table below shows the traceability from needs to modules and requirements.

**Table 1.6: Needs → modules → requirements traceability**

| Need | Module(s) | Functional requirements | Related NFR | Objective |
|---|---|---|---|---|
| N1 | MOD-02, MOD-05, MOD-06 | FR-02-01..04, FR-05-01..04, FR-06-01..03 | NFR-01, NFR-03 | OBJ-5 |
| N2 | MOD-04, MOD-05 | FR-04-01..04, FR-05-03, FR-05-04 | NFR-01 | OBJ-1 |
| N3 | MOD-03, MOD-09 | FR-03-01..04, FR-09-01, FR-09-02 | NFR-01, NFR-03 | OBJ-2 |
| N4 | MOD-07 | FR-07-01..05 | NFR-01, NFR-05, NFR-10 | OBJ-3 |
| N5 | MOD-08 | FR-08-01..04 | NFR-01, NFR-04, NFR-05 | OBJ-2, OBJ-4, OBJ-5 |
| N6 | MOD-11, MOD-01 | FR-11-03, FR-01-04 | NFR-04 | OBJ-4 |
| N7 | MOD-11 | FR-11-01, FR-11-02 | NFR-06 | OBJ-5 |
| N8 | MOD-01 (all modules) | FR-01-01..03, FR-01-05 | NFR-08, NFR-09, NFR-02 | – |
| N9 | MOD-10 | FR-10-01..03 | NFR-03 | OBJ-5 |
| N10 | MOD-02, MOD-03, MOD-10 | FR-02-04, FR-03-04, FR-10-04 | NFR-02 | – |
| N11 | MOD-12 | FR-12-01..06 | NFR-02, NFR-05 | OBJ-3, OBJ-5 |
| Constraints | – | – | NFR-07, NFR-11 | – |

**Summary of the functional baseline by module**

| Module | No. of FRs | Platform |
|---|---|---|
| MOD-01 Account & Profile | 5 | Both |
| MOD-02 Destinations & Places | 4 | Both |
| MOD-03 Trip Planner | 4 | Both |
| MOD-04 Budget & Expenses | 4 | Both |
| MOD-05 Restaurants/Activities/Rentals/Packages | 4 | Both |
| MOD-06 Maps & Nearby | 3 | Both |
| MOD-07 AI Camera | 5 | Both (camera capture optimized on Mobile) |
| MOD-08 AI Chatbot | 4 | Both |
| MOD-09 Recommendations | 2 | Both |
| MOD-10 Videos/Reviews/Bookings | 4 | Both |
| MOD-11 Safety/Weather/Language | 3 | Both |
| MOD-12 Admin Content Management | 6 | Web (Admin console) |
| **Total** | **48** | |

---

## 1.9 Platform Analysis: Why Web and Mobile

The analysis showed that the trip lifecycle has two distinct contexts (need N8, gap G6):

| Trip phase | Typical context | Best platform | Reason |
|---|---|---|---|
| Before the trip: research, itinerary, budget | Home or office, large screen, long sessions | **Web application** | Large screen for comparing places, editing day plans side by side with the map, viewing budget charts |
| During the trip: navigation, nearby, AI Camera, expenses | On the move, outdoors, one hand | **Mobile application** | Native camera for landmark photos, GPS for nearby places and routes, quick expense entry, one-tap emergency calls |
| After the trip: reviews, ratings | Either | Both | – |
| Content administration | Office | **Web (Admin console)** | Data tables, uploads and verification work need a desktop (TD-04) |

**Decision (TD-01, TD-02):** build a **Next.js web application** and a **React Native (Expo) mobile application for Android and iOS**. Both use **one FastAPI backend, one PostgreSQL/PostGIS database, one JWT-based authentication system and the same AI services**. A user's trips, budget, favorites and bookings are therefore available on both devices. Both clients are written in TypeScript, so the team can share data types and the API client, which reduces duplicated work. The feature-by-feature comparison is in `docs/shared/platform-matrix.md`.

**Geographic scope:** the first release targets selected Pakistani tourist and heritage destinations. The AI Camera supports a defined list of landmarks (TD-08). The team confirmed a list of 20 landmarks in 10 destinations (TD-21, Chapter 4 Table 4.12a; OQ-02).

---

## 1.10 Feasibility Study

### 1.10.1 Technical feasibility

| Requirement area | Technology (from proposal + TD-02) | Feasibility assessment |
|---|---|---|
| Web client | Next.js, TypeScript, Tailwind CSS | Mature, well-documented, free; the team has web development skills |
| Mobile client | React Native + Expo (TypeScript) | One codebase for Android and iOS; Expo Camera/Location cover the AI Camera and GPS needs; shares the language with the web client |
| Backend | Python, FastAPI | High-performance async API; automatic OpenAPI documentation; same language as the AI stack |
| Data & GIS | PostgreSQL + PostGIS, Redis | Free; PostGIS supports "nearby" radius queries and distances; Redis caches frequent queries |
| Maps | OpenStreetMap, MapLibre GL | Free and open data and libraries, with web and React Native bindings |
| Landmark recognition | Hugging Face Transformers, PyTorch | Fine-tuning a pre-trained vision model (e.g. ViT / EfficientNet) on a small curated dataset of selected landmarks is practical on free GPU resources (e.g. Google Colab / Kaggle). A limited landmark list keeps accuracy achievable |
| Chatbot | LangGraph-style agent, embeddings + FAISS (RAG), open-source LLM | RAG over the system's own data limits invented answers; open-source models avoid paid APIs. *Risk:* running an LLM on the server needs compute, which is mitigated by using a small open model or a free-tier inference endpoint |
| Recommendations | Scikit-learn, Pandas, NumPy | Content-based filtering with budget and interest constraints is straightforward |
| Deployment | Docker, Docker Compose, AWS/GCP | Reproducible environments; student credits and free tiers available |

**Technical risks and mitigations**

| Risk | Impact | Mitigation |
|---|---|---|
| Low recognition accuracy | AI Camera unreliable | Limit to selected landmarks; collect varied training photos; confidence threshold with a "not recognized" message (TD-06) |
| Limited compute for LLM | Slow chatbot | Small open model, caching (Redis), answer length limits |
| Two client apps double the UI work | Schedule slip | Shared TypeScript types and API client (monorepo, TD-03); the admin console is web-only |
| Incomplete tourism and cost data | Weak estimates | Admin console for data entry; manually collected and verified dataset for selected destinations |

**Conclusion:** technically feasible.

### 1.10.2 Operational feasibility

- The system addresses real, recurring problems (N1–N11) with familiar interaction patterns: search, maps, chat and camera.
- Users need no training. The mobile app follows standard Android/iOS navigation and the web app follows common website layouts (NFR-03).
- Urdu support (NFR-04) widens acceptance among local users.
- Admins maintain content through a web console, so no technical skills are needed to update places or heritage facts.

**Conclusion:** operationally feasible.

### 1.10.3 Economic feasibility

| Cost item | Estimate | Note |
|---|---|---|
| Development tools & frameworks | Free | All open source (proposal stack) |
| Maps & map data | Free | OpenStreetMap / MapLibre |
| Model training | Free | Free GPU notebooks (Colab/Kaggle) |
| Cloud hosting | Free tier / student credits | AWS/GCP education credits; Docker keeps the deployment portable |
| Android distribution | One-time Google Play developer fee (optional) | For the FYP demo the APK can be installed directly or run with Expo Go |
| iOS distribution | Annual Apple Developer fee (optional) | For the FYP demo the app can be run with Expo Go; store publishing is optional |
| Domain name | Low annual cost (optional) | A free subdomain can be used |

No paid commercial APIs are used (NFR-11). **Conclusion:** economically feasible at near-zero cost for the FYP scope.

### 1.10.4 Schedule feasibility

The proposal's Gantt chart (Figure P-2) plans the work over **7 months (M1–M7)**. Requirements and design are in M1–M2, core modules in M2–M5, AI Camera, chatbot and recommendations in M5–M6, integration and testing in M6–M7, and documentation and the demo in M7. Mobile development runs in parallel with the web tasks on the same backend. With four team members and a shared backend, this is achievable.

**Conclusion:** feasible, provided the landmark list is kept limited (OQ-02).

### 1.10.5 Legal and ethical feasibility

- **Privacy:** uploaded photos are used only for recognition and are not stored without consent. Personal data is protected with hashed passwords and HTTPS (NFR-02, NFR-10).
- **Data licensing:** OpenStreetMap data is used under its open license, with attribution. Training images will come from the team's own photos or openly licensed sources.
- **Accuracy:** heritage facts come from verified sources and are reviewed by an admin before publication (NFR-05).
- **No financial transactions:** booking records are informational only, which avoids payment regulations.

**Conclusion:** legally and ethically feasible.

---

## 1.11 Proposed Solution Overview

Based on the analysis, the proposed solution is a single tourism platform with two client applications on a shared backend and shared AI services:

![Figure 1.4: High-level overview of the proposed solution (Web + Mobile on a shared backend)](../diagrams/rendered/ch1-proposed-solution.png)

- **Web Application (Next.js):** detailed trip planning, budgets, maps, chatbot and AI Camera (upload or webcam), plus the **Admin console** for maintaining verified data.
- **Mobile Application (React Native/Expo, Android & iOS):** all tourist features, optimized for travelling: native camera for the AI Camera, GPS-based nearby places and routes, quick expense entry, and one-tap emergency contacts.
- **Shared backend (FastAPI):** one REST API, one authentication system and one PostgreSQL/PostGIS database, used by both apps.
- **AI services:** landmark recognition (Hugging Face/PyTorch), a RAG chatbot (LangGraph-style agent + FAISS) and recommendations with budget optimization (scikit-learn).

Chapter 2 specifies these requirements in detail, Chapter 3 analyzes them with UML, and Chapter 4 designs the architecture, database and interfaces.

---

## 1.12 Summary

This chapter documented the information-gathering process (questionnaire, interviews, observation of existing systems and literature review), and it identified the stakeholders and actors. It reviewed five research studies and five existing systems and showed that **no current solution combines** budget-constrained trip planning, expense tracking, a grounded chatbot, verified heritage recognition, Urdu support and both web and mobile access. The analysis produced eleven user needs, which were prioritized and mapped to **12 modules, 48 functional requirements and 11 non-functional requirements**. The feasibility study found the project technically, operationally, economically, schedule-wise and legally feasible. The questionnaire and interview data still have to be collected by the team (Appendix 1-C) to validate the priorities.

---

## References

1. Xie, J., Zhang, K., Chen, J., Zhu, T., Lou, R., Tian, Y., Xiao, Y. and Su, Y. (2024). TravelPlanner: A Benchmark for Real-World Planning with Language Agents. arXiv:2402.01622. https://arxiv.org/abs/2402.01622
2. Liu, B., Ge, J. and Wang, J. (2025). Vaiage: A Multi-Agent Solution to Personalized Travel Planning. arXiv:2505.10922. https://arxiv.org/abs/2505.10922
3. Smirnov, A., Kashevnik, A., Balandin, S. and Laizane, S. (2013). Intelligent Mobile Tourist Guide. In S. Balandin, S. Andreev and Y. Koucheryavy (eds.), *Internet of Things, Smart Spaces, and Next Generation Networking* (NEW2AN/ruSMART 2013), Lecture Notes in Computer Science, vol. 8121. Springer. https://doi.org/10.1007/978-3-642-40316-3_9
4. Gretzel, U., Sigala, M., Xiang, Z. and Koo, C. (2015). Smart tourism: foundations and developments. *Electronic Markets*, 25(3), 179–188. https://doi.org/10.1007/s12525-015-0196-8
5. Zhang et al. (2025). Multi-dimensional perceptual recognition of tourist destination using deep learning model and geographic information system. *PLoS ONE*, 20(2), e0318846. https://doi.org/10.1371/journal.pone.0318846 *(verified)*
6. Layla: AI travel agent, founded in 2023 by Jeremy Jauncey (founder of Beautiful Destinations) and Saad Saeed (co-founder of Flink), launched in November 2023. Sources: TechCrunch (29 Nov 2023), "Layla taps into AI and creator content to build a travel recommendation app"; TechCrunch (12 Feb 2024), "Travel startup Layla acquires AI itinerary-building bot". *(Verified 2026-12-21. The "Barline (2026)" source cited in the proposal could not be found and is replaced by these articles.)*
7. Mindtrip: AI travel platform, founded in 2023 in San Francisco; co-founder and CEO Andy Moss. Public launch announced 1 May 2024 (PR Newswire, "Mindtrip ushers in the future of travel planning with the launch of new AI-powered platform"); see also TechCrunch (7 Sep 2023), "Mindtrip AI travel agent". *(Verified 2026-12-21.)*
8. Google Maps, TripAdvisor, Google Lens: product features as publicly available at the time of writing.
9. IEEE Std 830-1998, *IEEE Recommended Practice for Software Requirements Specifications*.

> **Note on references (OQ-05, 2026-12-21).** All references were checked online. Three studies cited in the proposal (Pawar et al., 2026; Murali and P., 2026; Chakraborty and Biswal, 2026) could not be located in any library or search engine, so they were replaced by verified works on the same topics (references 1, 2 and 4). The Smirnov et al. work is the 2013 chapter (the proposal gives 2015). The proposal itself is kept unchanged as the approved document.

---

## Appendix 1-A: Questionnaire

*Ghoomo Hamary Sang: Travel Planning Survey (Google Forms; English with Urdu translation). Estimated time: 5 minutes. Responses are anonymous.*

**Section A: About you**
1. Age group: under 18 / 18–24 / 25–34 / 35–49 / 50+
2. Occupation: student / employed / self-employed / other
3. How often do you travel for leisure? Rarely / once a year / 2–3 times a year / more than 3 times a year

**Section B: Current planning habits**
4. Which device do you mainly use to **plan** a trip? Mobile / laptop or PC / both
5. Which apps or websites do you use for trip planning? (multiple choice: Google Maps, TripAdvisor, Instagram/TikTok, YouTube, Facebook groups, AI chatbots, travel agent, other)
6. How many different apps or websites do you usually use to plan one trip? 1 / 2–3 / 4–5 / more than 5
7. Which information is hardest to find? (multiple choice: tourist places, restaurants/local food, activities, transport/rentals, tour packages, total cost, reviews, safety/emergency info)
8. How long does planning a 3-day trip usually take you? Under 1 hour / 1–3 hours / 3–6 hours / more than a day

**Section C: Budget**
9. Do you set a fixed budget before travelling? Always / sometimes / never
10. How often do you spend more than you planned? Never / sometimes / often / always
11. How useful would an automatic trip cost estimate with expense tracking be? (1 = not useful … 5 = very useful)

**Section D: Heritage sites and AI features**
12. Have you visited a historical place without knowing its history or name? Yes / no
13. How useful would it be to take a photo of a monument and instantly see verified information about it? (1–5)
14. Would you use an AI chatbot to answer travel questions and help plan? Yes / maybe / no
15. How useful would an automatically generated day-by-day plan within your budget be? (1–5)
16. How important is safety and emergency information (helplines, hospitals) for a destination? (1–5)

**Section E: Platform and language**
17. Preferred language for a tourism app: English / Urdu / both
18. Where would you prefer to use such a system? Mobile app / website / both (website for planning, app while travelling)

**Open questions**
- What is the biggest problem you face when planning a trip?
- Which feature would make you use a travel planning app regularly?

## Appendix 1-B: Interview Guide

*Semi-structured, 15–20 minutes. Consent will be requested before notes are taken.*

**For travelers / students**
1. Describe how you planned your last trip, step by step.
2. Which tools did you use, and what frustrated you about them?
3. How did you estimate and control your trip budget? Did you overspend? Why?
4. At historical sites, how did you learn about what you were seeing? Was the information reliable?
5. Would you trust an AI that identifies a monument from a photo? What would make you trust it?
6. When would you use a phone app and when a website during a trip?
7. Do you prefer Urdu or English for travel information?

**For a tour operator**
1. How do you calculate the cost of a trip package (transport, stay, food, entry tickets)?
2. What questions do tourists ask most often before and during trips?
3. What safety and emergency information should every tourist have?
4. What mistakes do self-planning travelers commonly make?

**For a local guide**
1. Which landmarks do tourists most often ask about? (input for the AI Camera landmark list, OQ-02)
2. Which historical facts do tourists want to know about each landmark?
3. Where can verified historical information about these sites be obtained?

## Appendix 1-C: Survey and Interview Results Plan (OQ-03)

> **Status at submission of Deliverable-I:** primary data collection is **in progress**. The questionnaire (Appendix 1-A) and interview guide (Appendix 1-B) are final. No results are reported here, because none may be invented (§1.4.5). The requirement baseline in §1.8 rests on the proposal, the literature (§1.5) and the existing-system study (§1.6); the results below will be used only to confirm or re-prioritize it, through the registry, without changing any requirement ID.

| Item | Plan |
|---|---|
| Survey | Google Forms, English with Urdu translation; target at least 30 respondents (university students, travel groups, families) |
| Interviews | 3–5 semi-structured interviews: frequent travelers or students, one tour operator, one local guide |
| Analysis | Percentages for multiple-choice questions, mean scores for 1–5 scales, themes from open answers and interview notes |

| Question | Measure to report | Supports need | Decision rule for priority |
|---|---|---|---|
| Q6 – apps per trip | % per answer option | N1 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q7 – hardest information to find | % per answer option | N1, N9 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q8 – planning time | % per answer option | N3 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q9–Q11 – budget behaviour | Mean score (1–5) and % choosing 4–5 | N2 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q12–Q13 – heritage recognition | Mean score (1–5) and % choosing 4–5 | N4 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q14 – chatbot | % per answer option | N5 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q15 – itinerary | Mean score (1–5) and % choosing 4–5 | N3 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q16 – safety | Mean score (1–5) and % choosing 4–5 | N7 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q17 – language | % per answer option | N6 | Confirm if most respondents support the need; raise or lower the priority otherwise |
| Q18 – platform | % per answer option | N8 | Confirm if most respondents support the need; raise or lower the priority otherwise |

**Interview findings:** will be summarized by theme (pain points, cost estimation, heritage information sources, trust in AI, language and device use) once the interviews are held.
