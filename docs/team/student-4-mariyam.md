# Student 4: Mariyam · Chapter 4: Design

**File:** `docs/04-chapter4-design/chapter4.md` · **Branch:** `docs/chapter4-mariyam` · **Status:** ✅ Drafted 2026-12-21 (awaiting peer review)
**Input:** Use cases, domain model and SSDs from Ch3; NFRs from Ch2; TD log.
> Ch2 and Ch3 were not yet written, so the design traces to the registry FR/NFR IDs. Add a UC column to Tables 4.12/4.14 once Ch3 exists.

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
- [ ] Peer review by Iqra Kiran *(her task)*
- [ ] Mariyam reviews Ch3 (Samreen): *blocked until Ch3 is written*
- [ ] Add UC-nn column to Tables 4.12 and 4.14 after Ch3
- [ ] Supervisor approval of Open-Meteo + OSRM (OQ-04 / TD-13)
- [ ] Final landmark list (OQ-02) → dataset size in §4.8.1
