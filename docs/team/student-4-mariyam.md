# Student 4: Mariyam · Chapter 4: Design

**File:** `docs/04-chapter4-design/chapter4.md` · **Branch:** `docs/chapter4-mariyam` · **Status:** ✅ Complete and peer-reviewed 2026-12-21
**Input:** Use cases, domain model and SSDs from Ch3; NFRs from Ch2; TD log.
> The design traces to the registry FR/NFR IDs and, since 2026-12-21, to the Ch3 use cases (UC column in Tables 4.12 and 4.14). Ch2 is final since 2026-12-21 (no ID changes).

## Task checklist
- [x] 4.1 System architecture (layered client–server: Web + Mobile clients → FastAPI → services → PostgreSQL/PostGIS, Redis, FAISS, model store)
- [x] 4.2 Component diagram, monorepo structure (TD-03)
- [x] 4.3 Deployment diagram (Docker Compose on AWS/GCP; app stores for mobile)
- [x] 4.4 Detailed class diagram
- [x] 4.5 Design sequence diagrams: AI Camera pipeline, chatbot RAG, itinerary + budget generation, login/token refresh
- [x] 4.6 ERD + data dictionary + `schema.sql`; finalize entity names in the registry §8
- [x] 4.7 REST API design (endpoint table)
- [x] 4.8 AI/algorithm design (recognition model + threshold, RAG pipeline, recommendation + budget filtering pseudocode)
- [x] 4.9 Security design (auth, RBAC, data protection)
- [x] 4.10 UI design: web site map, mobile navigation map, low-fidelity wireframes for key screens on both platforms
- [x] Peer review by Iqra Kiran: done 2026-12-21, five fixes applied (`docs/progress/peer-review-ch4-iqra-kiran.md`)
- [x] Mariyam reviews Ch3 (Samreen): done 2026-12-21
- [x] Add UC-nn column to Tables 4.12 and 4.14 after Ch3: done 2026-12-21 (42 endpoints and 12 modules mapped; all 34 UCs covered)
- [x] Supervisor approval of Open-Meteo + OSRM (OQ-04 / TD-13): approved 2026-12-21, TD-13 Accepted
- [x] Landmark list → dataset size in §4.8.1: shortlist of 20 landmarks in 10 destinations proposed (Table 4.12a, TD-21); dataset ≥ 3,000 photos + ≥ 300 "other building" photos
- [x] OQ-08 answered: reviews post-moderated (TD-22); schema `review_status` = `visible`/`hidden`
- [ ] **Team action:** confirm or change the landmark shortlist (OQ-02); the dataset size follows automatically
- [x] Rebuild the DOCX with `python tools/build_docx.py`: done 2026-12-21, all five parts included
