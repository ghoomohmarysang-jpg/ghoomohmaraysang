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

