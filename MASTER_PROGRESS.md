# MASTER PROGRESS: Deliverable-I

**Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
**Platforms:** Web (Next.js) + Mobile (React Native/Expo) · shared FastAPI backend, PostgreSQL/PostGIS, JWT auth, AI services
**Last updated:** 2026-12-19

Legend: ✅ Done · 🟡 In progress · ⏳ Pending · 👥 Needs team input

## Overall status

| # | Deliverable-I item (official order) | Owner | Status | Branch |
|---|---|---|---|---|
| 0 | Project Proposal (Markdown + platform addendum; source docx updated) | Team | ✅ | `docs/project-structure`, `docs/source-files` |
| 1 | Chapter 1: Gathering & Analyzing Information | Iqra Kiran | ✅ (awaiting survey data 👥) | `docs/chapter1-iqra-kiran` / `docs/chapter1-iqra-kiran-parts` |
| 2 | Chapter 2: Software Requirement Specification | Atiqa | ⏳ | – |
| 3 | Chapter 3: Analysis | Samreen | ⏳ | – |
| 4 | Chapter 4: Design | Mariyam | ⏳ | – |
| 5 | Compiled DOCX (`output/`, regenerate per chapter) | Team | 🟡 Proposal + Ch1 | `tools/docx-build` |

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

## Chapter 2: Atiqa · Chapter 3: Samreen · Chapter 4: Mariyam
Pending. Scheduled for later rounds. See the checklists in `docs/team/`.

## Git branches (all pushed to `origin`, none merged into `main` yet)

| Branch | Built from | Contents | Status |
|---|---|---|---|
| `main` | – | First commit (original proposal docx) | Pushed |
| `docs/source-files` | `main` | Updated proposal docx + official Deliverable-I structure image | Pushed |
| `docs/project-structure` | `main` | Documentation structure, proposal Markdown, registry, platform matrix, decisions, glossary, open questions, team plan, tracker | Pushed |
| `docs/chapter1-iqra-kiran` | `docs/project-structure` | Chapter 1 as one commit + FR-01-03 traceability fix | Pushed |
| `docs/chapter1-iqra-kiran-parts` | `docs/project-structure` | **Same Chapter 1 content** split into 7 commits (diagrams, 1.1–1.4, 1.5–1.6, 1.7–1.8, 1.9–1.12, appendices, tracker) | Pushed |
| `tools/docx-build` | `docs/chapter1-iqra-kiran` | Diagram renderer, consistency checker, DOCX builder, rendered PNGs, compiled DOCX, progress report 01 | Pushed |
| `docs/update-progress` | `tools/docx-build` | This tracker/progress update | Local → push |

**Suggested merge order into `main`:** (1) `docs/source-files`, then (2) `docs/update-progress`, which already contains `docs/project-structure`, Chapter 1 and the tools. The two Chapter 1 branches hold identical content, so keep **one** (the parts branch if you want the history split by section) and delete the other after merging.
**Naming for next rounds:** `docs/chapter2-atiqa`, `docs/chapter3-samreen`, `docs/chapter4-mariyam`, each built from the latest merged state.

## Open questions needing your input
See `docs/shared/open-questions.md` (OQ-01 SRS sample, OQ-02 landmark list, OQ-03 survey results, OQ-04 weather/routing API, OQ-05 citations, OQ-06 title-page details).

## Change log
| Date | Change |
|---|---|
| 2026-12-19 | Added a branch map and merge order; recorded the Chapter 1 parts branch, the source-files commit and the push to GitHub |
| 2026-12-19 | Re-rendered Chapter 1 diagrams (output identical to the committed images) |
| 2026-12-19 | Committed Chapter 1 again in 7 parts on `docs/chapter1-iqra-kiran-parts`; committed the updated proposal docx + Deliverable-I image on `docs/source-files`; pushed all branches |
| 2026-12-19 | Added tooling; consistency check 0 errors; built DOCX (Proposal + Ch1). See docs/progress/progress-report-01.md |
| 2026-12-19 | Chapter 1 drafted: stakeholders, techniques, literature, existing systems, needs N1–N11 → 48 FR / 11 NFR, platform analysis, feasibility, appendices |
| 2026-12-19 | Created the documentation structure, registry, decisions, team plan and proposal conversion |
