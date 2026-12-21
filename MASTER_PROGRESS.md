# MASTER PROGRESS: Deliverable-I

**Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
**Platforms:** Web (Next.js) + Mobile (React Native/Expo) · shared FastAPI backend, PostgreSQL/PostGIS, JWT auth, AI services
**Last updated:** 2026-12-21

Legend: ✅ Done · 🟡 In progress · ⏳ Pending · 👥 Needs team input

## Overall status

| # | Deliverable-I item (official order) | Owner | Status | Branch |
|---|---|---|---|---|
| 0 | Project Proposal (Markdown + platform addendum; source docx updated) | Team | ✅ | `docs/project-structure`, `docs/source-files` |
| 1 | Chapter 1: Gathering & Analyzing Information | Iqra Kiran | ✅ (awaiting survey data 👥) | `docs/chapter1-iqra-kiran` / `docs/chapter1-iqra-kiran-parts` |
| 2 | Chapter 2: Software Requirement Specification | Atiqa | ✅ complete, peer-reviewed by Samreen (OQ-01 remap if the sample arrives) | `docs/chapter2-atiqa`, `docs/chapter2-review-samreen` |
| 3 | Chapter 3: Analysis | Samreen | ✅ complete, peer-reviewed by Mariyam; §3.8 re-checked against final Ch2 | `docs/chapter3-samreen` |
| 4 | Chapter 4: Design | Mariyam | ✅ complete, traced to Ch3 use cases, peer-reviewed by Iqra Kiran | `docs/chapter4-mariyam`, `docs/chapter4-review-iqra` |
| 5 | Compiled DOCX (`output/`, regenerate per chapter) | Team | ✅ rebuilt 2026-12-21 with Proposal + Ch1–Ch4 (42 figures, 97 tables); title page still needs OQ-06 details | `tools/docx-build` |

## Foundation
| Item | Status |
|---|---|
| Documentation folder structure | ✅ |
| Requirements & ID registry (OBJ, ACT, MOD, FR/NFR baseline) | ✅ |
| Platform matrix (web vs mobile) | ✅ |
| Technical decisions log (TD-01..20) | ✅ |
| Glossary | ✅ |
| Open questions log (OQ-01..07) | ✅ |
| Work distribution + 4 student checklists | ✅ |
| Tools: render_diagrams / check_consistency / build_docx | ✅ |
| All branches pushed to GitHub | ✅ |

## Chapter 1: Iqra Kiran
| Section | Status |
|---|---|
| 1.1–1.12 chapter sections (4 diagrams, 6 tables + comparison) | ✅ |
| Appendices (questionnaire, interview guide, results template) | ✅ |
| Verify Layla/Mindtrip citations, complete paper bibliographic details | ✅ all references verified; 3 unlocatable papers replaced by verified works; OQ-05 closed |
| Peer review by Atiqa | ✅ accepted with 3 small corrections (`docs/progress/peer-review-ch1-atiqa.md`) |
| Real survey/interview results | 👥 OQ-03 |

## Chapter 3: Samreen
| Section | Status |
|---|---|
| 3.1–3.2 Use case diagrams (whole system + 5 groups), UC-01..UC-34 in registry §7 | ✅ |
| 3.3 Use case descriptions (10 fully dressed, 22 brief) | ✅ |
| 3.4 Activity diagrams (6, with web vs mobile differences) | ✅ |
| 3.5 System sequence diagrams (7) + system operations list | ✅ |
| 3.6 Domain model (21 conceptual classes) | ✅ |
| 3.7 State diagrams (Trip, BookingRecord, HeritageInfo) | ✅ |
| 3.8 Traceability FR → UC (48/48) | ✅ |
| TD-19 (guest AI access; was TD-13 before merge with Ch4) accepted · OQ-07 answered: second admin verifies (TD-20) | ✅ |
| Re-check §3.8 against final Chapter 2 | ✅ no mapping changed; UC-04/09/13/16/20 updated with Ch2 details |
| Peer review by Mariyam | ✅ |

## Chapter 4: Mariyam
| Section | Status |
|---|---|
| 4.1 Architecture · 4.2 Components/monorepo (TD-03 accepted) · 4.3 Deployment | ✅ |
| 4.4 Domain + service class diagrams · 4.5 Four design sequence diagrams | ✅ |
| 4.6 ERD, data dictionary, `schema.sql` (26 tables); registry §8 finalized | ✅ |
| 4.7 REST API (42 endpoints) · 4.8 AI/algorithm design · 4.9 Security (TD-05 accepted) | ✅ |
| 4.10 Web site map, mobile navigation map, 8 low-fidelity wireframes | ✅ |
| 4.11 Traceability (modules/NFR → design) | ✅ |
| Peer review by Iqra Kiran | ✅ five fixes: heritage workflow columns, account and chat-session delete endpoints, derived booking *Completed*, recommendation reason |
| UC column against Chapter 3 (Tables 4.12, 4.14; 34/34 UCs covered) | ✅ |
| Weather/routing approval | ✅ supervisor approved Open-Meteo + OSRM (TD-13 Accepted, OQ-04) |
| AI Camera landmark list → dataset size (§4.8.1) | ✅ 20 landmarks in 10 destinations confirmed by the team (Table 4.12a, TD-21; OQ-02 closed) |
| Review moderation (OQ-08) | ✅ post-moderated (TD-22); schema `visible`/`hidden` |
| Rebuild DOCX with Ch4 | ✅ rebuilt 2026-12-21 with `python tools/build_docx.py` (all five parts) |

## Chapter 2: Atiqa
| Section | Status |
|---|---|
| 2.1 Introduction (purpose, scope, definitions, references, overview) | ✅ |
| 2.2 Overall description: context diagram, product functions, user classes, operating environment, constraints C-1..C-12, assumptions D-1..D-8 | ✅ |
| 2.3 Functional requirements: 12 module tables, 48 FRs (30 M / 17 S / 1 C), web vs mobile notes | ✅ |
| 2.4 External interfaces: UI, hardware, software, communications | ✅ |
| 2.5 NFR-01..11 with fit criteria and verification; safety; business rules | ✅ |
| 2.6 Traceability OBJ → FR, enabling FRs, NFR → OBJ, changes vs baseline · 2.7 summary | ✅ |
| Registry §5–§6 final (no ID/priority/platform change; NFR fit criteria) | ✅ |
| Peer review of Ch1 (Atiqa’s duty) | ✅ |
| Peer review by Samreen | ✅ two fixes (age range, trip duration); OQ-08 raised (review moderation) |
| Remap to the university SRS sample | 👥 OQ-01 (sample not provided) |

## Git branches
**All branches are merged into `main`:** `docs/source-files` and `docs/update-progress` (PR #1, PR #2; the latter contains `docs/project-structure`, Chapter 1 and the tools), `docs/chapter1-iqra-kiran-parts` (merged by Iqra Kiran, no file changes), and the Chapter 3 and Chapter 4 branches below.

| Branch | Built from | Contents | Status |
|---|---|---|---|
| `docs/chapter3-samreen` | `main` | Chapter 3 in 5 commits (diagrams, 3.0–3.3, 3.4–3.5, 3.6–3.7, 3.8) + registry §7, TD-19 (first numbered TD-13), OQ-07 | Merged into `main` |
| `docs/update-progress-ch3` | `docs/chapter3-samreen` | This tracker, Samreen's checklist, progress report 02 | Merged into `main` |
| `docs/chapter4-mariyam` | `main` | Chapter 4 in 6 commits: diagrams, 4.1–4.3, 4.4–4.5, 4.6 + schema, 4.7–4.9, 4.10–4.12 + tracker | Merged into `main` |
| `docs/chapter2-atiqa` | `main` | Chapter 2 in 5 commits (context diagram, 2.1–2.2, 2.3, 2.4–2.5, 2.6 + registry) + Ch1 peer review + trackers | Merged into `main` |
| `docs/chapter4-mariyam-remaining` | `main` | Mariyam’s remaining items: OQ-04 approval, landmark shortlist + dataset size (TD-21), OQ-08 post-moderation (TD-22) | Merged into `main` |
| `docs/chapter4-review-iqra` | `main` | Iqra Kiran’s Ch4 peer review: schema/API/diagram fixes, review record, trackers | Merged into `main` |
| `docs/chapter2-review-samreen` | `main` | Samreen’s Ch2 peer review: Ch2 v1.1 fixes, Ch3 use case updates, OQ-08, review record, trackers | Merged into `main` |

### Earlier branches

| Branch | Built from | Contents | Status |
|---|---|---|---|
| `main` | – | First commit (original proposal docx) | Pushed |
| `docs/source-files` | `main` | Updated proposal docx + official Deliverable-I structure image | Pushed |
| `docs/project-structure` | `main` | Documentation structure, proposal Markdown, registry, platform matrix, decisions, glossary, open questions, team plan, tracker | Pushed |
| `docs/chapter1-iqra-kiran` | `docs/project-structure` | Chapter 1 as one commit + FR-01-03 traceability fix | Pushed |
| `docs/chapter1-iqra-kiran-parts` | `docs/project-structure` | **Same Chapter 1 content** split into 7 commits (diagrams, 1.1–1.4, 1.5–1.6, 1.7–1.8, 1.9–1.12, appendices, tracker) | Pushed |
| `tools/docx-build` | `docs/chapter1-iqra-kiran` | Diagram renderer, consistency checker, DOCX builder, rendered PNGs, compiled DOCX, progress report 01 | Pushed |
| `docs/update-progress` | `tools/docx-build` | This tracker/progress update | Pushed |

**Suggested merge order into `main`:** (1) `docs/source-files`, then (2) `docs/update-progress`, which already contains `docs/project-structure`, Chapter 1 and the tools. The two Chapter 1 branches hold identical content, so keep **one** (the parts branch if you want the history split by section) and delete the other after merging.
**Naming for next rounds:** `docs/chapter2-atiqa`, `docs/chapter3-samreen`, `docs/chapter4-mariyam`, each built from the latest merged state.

## Open questions needing your input
See `docs/shared/open-questions.md` (OQ-01 SRS sample, OQ-03 survey results, OQ-06 title-page details). Answered: OQ-02 (TD-21), OQ-05, OQ-04 (TD-13), OQ-07 (TD-20), OQ-08 (TD-22).

## Change log
| Date | Change |
|---|---|
| 2026-12-21 | Deliverable-I made submission-ready: Appendix 1-C rewritten as a results plan (data collection in progress, nothing invented); title-page placeholder removed; DOCX rebuilt with 0 placeholders. Open: OQ-01 (SRS sample), OQ-03 (real survey results) |
| 2026-12-21 | Chapter 1 references completed (OQ-05 closed): Pawar et al., Murali and P., Chakraborty and Biswal could not be located and were replaced by verified works (Xie et al. 2024, Liu et al. 2025, Gretzel et al. 2015); Smirnov et al. corrected to 2013; Table 1.3 and §1.5.1 updated; DOCX rebuilt |
| 2026-12-21 | Team decisions: landmark list accepted (TD-21, TD-08 Accepted, OQ-02 closed); TD-12 guest access Accepted; Ch2 v1.3; DOCX rebuilt. Title page left blank for now (OQ-06) |
| 2026-12-21 | Compiled DOCX rebuilt with the real Python tools (render, check: 0 errors / 0 warnings, build): Proposal + Ch1–Ch4, 42 figures, 97 tables. Remaining placeholders: title page (OQ-06) and Appendix 1-C (OQ-03) |
| 2026-12-21 | Iqra Kiran’s remaining items: OQ-05 citations checked: Layla and Mindtrip verified and re-cited, Zhang et al. (2025) completed with DOI, Smirnov et al. matched to a 2013 chapter; Pawar, Murali, Chakraborty & Biswal not found online (still open). Survey/interviews (OQ-03) still need real responses from the team |
| 2026-12-21 | Mariyam’s remaining items: supervisor approved Open-Meteo + OSRM (TD-13 Accepted, OQ-04 closed); AI Camera shortlist of 20 landmarks and dataset size added to Ch4 §4.8.1 (TD-21 Proposed, OQ-02 awaiting team confirmation); OQ-08 answered: reviews post-moderated (TD-22), schema and Ch4 updated; Ch2 v1.2 |
| 2026-12-21 | Iqra Kiran peer-reviewed Chapter 4: `heritage_info` status/pending_content/rejection_reason (Ch3 §3.7.3), DELETE `/users/me` and chat sessions, heritage reject endpoint, booking *Completed* derived, recommendation reason; ERD and class diagram re-rendered. All four peer reviews are now done |
| 2026-12-21 | Samreen peer-reviewed Chapter 2: age range and trip duration aligned with the Ch4 schema (Ch2 v1.1); Ch3 UC-04/09/13/16/20 updated; §3.8 re-checked (no change); OQ-08 raised on review moderation timing |
| 2026-12-21 | Chapter 2 (Atiqa) complete: SRS §2.1–2.7, context diagram, 48 FRs as shall-statements, NFR fit criteria, OBJ → FR traceability; registry §5–§6 final (no ID changes); Atiqa’s peer review of Chapter 1 done (3 small fixes). See docs/progress/progress-report-03.md |
| 2026-12-21 | Chapter 4: added a UC (Ch3) column to Table 4.12 (42 endpoints) and Table 4.14 (12 modules), covering all 34 use cases; updated the §4.1 input-status note and the §4.12 open items |
| 2026-12-21 | Chapter 3 finished: Mariyam peer review done; TD-19 accepted; OQ-07 answered with TD-20 (second admin verifies heritage records), applied to UC-30, §3.7.3, 3 Ch3 diagrams, Ch4 §4.6/§4.7/§4.9 and `schema.sql`; Ch4 rate limits now cover guests per IP |
| 2026-12-21 | Merged Chapter 4 into `main` with Chapter 3; removed conflict markers committed by the "docs update" merge; Ch3's guest-AI decision renumbered TD-13 → TD-19 (Ch4 had also used TD-13) |
| 2026-12-21 | Chapter 4 drafted by Mariyam: 12 diagrams, schema.sql (26 tables), 42 endpoints, AI/security/UI design; registry §8 finalized; TD-03/TD-05 accepted; TD-13..18 added |
| 2026-12-21 | Chapter 3 (Samreen) drafted: 34 use cases, 23 diagrams, FR → UC 48/48; TD-13 (now TD-19) and OQ-07 added; consistency check 0 errors. See docs/progress/progress-report-02.md |
| 2026-12-19 | Added a branch map and merge order; recorded the Chapter 1 parts branch, the source-files commit and the push to GitHub |
| 2026-12-19 | Re-rendered Chapter 1 diagrams (output identical to the committed images) |
| 2026-12-19 | Committed Chapter 1 again in 7 parts on `docs/chapter1-iqra-kiran-parts`; committed the updated proposal docx + Deliverable-I image on `docs/source-files`; pushed all branches |
| 2026-12-19 | Added tooling; consistency check 0 errors; built DOCX (Proposal + Ch1). See docs/progress/progress-report-01.md |
| 2026-12-19 | Chapter 1 drafted: stakeholders, techniques, literature, existing systems, needs N1–N11 → 48 FR / 11 NFR, platform analysis, feasibility, appendices |
| 2026-12-19 | Created the documentation structure, registry, decisions, team plan and proposal conversion |
