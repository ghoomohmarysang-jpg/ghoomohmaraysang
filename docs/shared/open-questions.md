# Open Questions (need team / supervisor input)

| ID | Question | Affects | Owner | Status |
|---|---|---|---|---|
| OQ-01 | The Deliverable-I sheet says the SRS should follow a "Sample Attached". Can the team add the university's SRS sample to the repo so Chapter 2 can be remapped to it? (IEEE 830 is used until then, TD-10.) | Ch2 | Atiqa / Supervisor | Open |
| OQ-02 | Which cities/destinations, and which **landmarks for the AI Camera** (suggested 15–25), are in scope for the first release? | Ch1 §1.9, Ch2, Ch4 dataset | Whole team | Open |
| OQ-03 | **Survey and interview results:** Chapter 1 includes the questionnaire and interview guide, but real responses must be collected by the team. No results have been invented. Please run the survey (target ≥ 30 respondents) and fill in Appendix 1-C. | Ch1 §1.4 and Appendix | Iqra Kiran | Open |
| OQ-04 | Which weather API (e.g. Open-Meteo, free, no key) and which routing service (e.g. OSRM public demo / self-hosted) are acceptable to the supervisor? **Ch4 proposes Open-Meteo + OSRM (TD-13); supervisor approval still needed.** | Ch2 interfaces, Ch4 | Mariyam | Open (proposal made) |
| OQ-05 | The citation details in the proposal for Layla ("Barline 2026") and Mindtrip ("Andy Moss, 2024") should be checked against the original sources before final submission. | Ch1 §1.5 references | Iqra Kiran | Open |
| OQ-06 | Supervisor name, university/department name and session year for the title page. | DOCX title page | Team | Open |
| OQ-07 | Heritage verification: may the admin who wrote a heritage record also verify it, or must a **second admin** verify it (four-eyes check)? Chapter 3 models one Admin role and leaves this open (UC-30, HeritageInfo state diagram). | Ch3 §3.3, §3.7; Ch4 RBAC | Samreen / Mariyam / Supervisor | **Answered 2026-12-21:** a second admin must verify (TD-20) |
| OQ-08 | Review moderation: Chapters 2 and 3 publish a review at once and let an admin hide it later (FR-10-02, FR-10-03, UC-23 ext. 5a), while the Chapter 4 schema stores new reviews as `pending` and counts only approved ones. Should reviews be **post-moderated** (shown at once) or **pre-moderated** (shown after admin approval)? | Ch2 FR-10-02/03, Ch3 UC-23/UC-33, Ch4 `review.status`, rating view | Samreen / Mariyam / Supervisor | Open (raised in the Ch2 peer review) |
