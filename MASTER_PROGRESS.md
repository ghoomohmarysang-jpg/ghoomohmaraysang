# MASTER PROGRESS: Deliverable-I

**Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
**Platforms:** Web (Next.js) + Mobile (React Native/Expo) · shared FastAPI backend, PostgreSQL/PostGIS, JWT auth, AI services
<<<<<<< HEAD
**Last updated:** 2026-12-21
=======
**Last updated:** 2026-12-19
>>>>>>> cfe376ed1a687f6bf0e973a1f84c3b6eaed47fe3

Legend: ✅ Done · 🟡 In progress · ⏳ Pending · 👥 Needs team input

## Overall status

| # | Deliverable-I item (official order) | Owner | Status | Branch |
|---|---|---|---|---|
| 0 | Project Proposal (Markdown + platform addendum; source docx updated) | Team | ✅ | `docs/project-structure`, `docs/source-files` |
| 1 | Chapter 1: Gathering & Analyzing Information | Iqra Kiran | ✅ (awaiting survey data 👥) | `docs/chapter1-iqra-kiran` / `docs/chapter1-iqra-kiran-parts` |
| 2 | Chapter 2: Software Requirement Specification | Atiqa | ⏳ | – |
<<<<<<< HEAD
| 3 | Chapter 3: Analysis | Samreen | ✅ (awaiting peer review by Mariyam) | `docs/chapter3-samreen` |
| 4 | Chapter 4: Design | Mariyam | ⏳ | – |
| 5 | Compiled DOCX (`output/`, regenerate per chapter) | Team | 🟡 Proposal + Ch1 (rebuild needed to include Ch3: run `python tools/build_docx.py`) | `tools/docx-build` |
=======
| 3 | Chapter 3: Analysis | Samreen | ⏳ | – |
| 4 | Chapter 4: Design | Mariyam | ⏳ | – |
| 5 | Compiled DOCX (`output/`, regenerate per chapter) | Team | 🟡 Proposal + Ch1 | `tools/docx-build` |
>>>>>>> cfe376ed1a687f6bf0e973a1f84c3b6eaed47fe3

## Foundation
| Item | Status |
|---|---|
| Documentation folder structure | ✅ |
| Requirements & ID registry (OBJ, ACT, MOD, FR/NFR baseline) | ✅ |
| Platform matrix (web vs mobile) | ✅ |
| Technical decisions log (TD-01..12) | ✅ |
| Glossary | ✅ |
| Open questions log (OQ-01..06) | ✅ |
| Work distribution + 4 student checklists | ✅ |
| Tools: render_diagrams / check_consistency / build_docx | ✅ |
| All branches pushed to GitHub | ✅ |

## Chapter 1: Iqra Kiran
| Section | Status |
|---|---|
| 1.1–1.12 chapter sections (4 diagrams, 6 tables + comparison) | ✅ |
| Appendices (questionnaire, interview guide, results template) | ✅ |
| Verify Layla/Mindtrip citations, complete paper bibliographic details | 👥 OQ-05 |
| Peer review by Atiqa | ⏳ |
| Real survey/interview results | 👥 OQ-03 |

<<<<<<< HEAD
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
| Confirm TD-13 (guest AI access), answer OQ-07 (second-admin verification) | 👥 |
| Re-check §3.8 against final Chapter 2 | ⏳ |
| Peer review by Mariyam | ⏳ |

## Chapter 2: Atiqa · Chapter 4: Mariyam
Pending. Scheduled for later rounds. See the checklists in `docs/team/`.

## Git branches
**All branches are merged into `main`:** `docs/source-files` and `docs/update-progress` (PR #1, PR #2; the latter contains `docs/project-structure`, Chapter 1 and the tools), `docs/chapter1-iqra-kiran-parts` (merged by Iqra Kiran, no file changes), and the Chapter 3 branches below.

| Branch | Built from | Contents | Status |
|---|---|---|---|
| `docs/chapter3-samreen` | `main` | Chapter 3 in 5 commits (diagrams, 3.0–3.3, 3.4–3.5, 3.6–3.7, 3.8) + registry §7, TD-13, OQ-07 | Merged into `main` |
| `docs/update-progress-ch3` | `docs/chapter3-samreen` | This tracker, Samreen's checklist, progress report 02 | Merged into `main` |

### Earlier branches
=======
## Chapter 2: Atiqa · Chapter 3: Samreen · Chapter 4: Mariyam
Pending. Scheduled for later rounds. See the checklists in `docs/team/`.

## Git branches (all pushed to `origin`, none merged into `main` yet)
>>>>>>> cfe376ed1a687f6bf0e973a1f84c3b6eaed47fe3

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
<<<<<<< HEAD
See `docs/shared/open-questions.md` (OQ-01 SRS sample, OQ-02 landmark list, OQ-03 survey results, OQ-04 weather/routing API, OQ-05 citations, OQ-06 title-page details, OQ-07 second-admin heritage verification).
=======
See `docs/shared/open-questions.md` (OQ-01 SRS sample, OQ-02 landmark list, OQ-03 survey results, OQ-04 weather/routing API, OQ-05 citations, OQ-06 title-page details).
>>>>>>> cfe376ed1a687f6bf0e973a1f84c3b6eaed47fe3

## Change log
| Date | Change |
|---|---|
<<<<<<< HEAD
| 2026-12-21 | Chapter 3 (Samreen) drafted: 34 use cases, 23 diagrams, FR → UC 48/48; TD-13 and OQ-07 added; consistency check 0 errors. See docs/progress/progress-report-02.md |
=======
>>>>>>> cfe376ed1a687f6bf0e973a1f84c3b6eaed47fe3
| 2026-12-19 | Added a branch map and merge order; recorded the Chapter 1 parts branch, the source-files commit and the push to GitHub |
| 2026-12-19 | Re-rendered Chapter 1 diagrams (output identical to the committed images) |
| 2026-12-19 | Committed Chapter 1 again in 7 parts on `docs/chapter1-iqra-kiran-parts`; committed the updated proposal docx + Deliverable-I image on `docs/source-files`; pushed all branches |
| 2026-12-19 | Added tooling; consistency check 0 errors; built DOCX (Proposal + Ch1). See docs/progress/progress-report-01.md |
| 2026-12-19 | Chapter 1 drafted: stakeholders, techniques, literature, existing systems, needs N1–N11 → 48 FR / 11 NFR, platform analysis, feasibility, appendices |
| 2026-12-19 | Created the documentation structure, registry, decisions, team plan and proposal conversion |
