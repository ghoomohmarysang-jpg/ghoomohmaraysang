# Progress Report 01: 2026-12-19

**Round scope:** Documentation foundation + Chapter 1 (Iqra Kiran)

## Completed
| Part | Branch | Result |
|---|---|---|
| Documentation structure, proposal conversion (with Web+Mobile addendum), ID registry, platform matrix, decisions log (TD-01..12), glossary, open questions, work distribution, 4 student checklists, MASTER_PROGRESS | `docs/project-structure` | ✅ |
| Chapter 1: Gathering & Analyzing Information: 12 sections, 4 diagrams, needs N1–N11 traced to 12 modules / 48 FR / 11 NFR, feasibility study, questionnaire + interview guide + results template | `docs/chapter1-iqra-kiran` | ✅ |
| Tooling: diagram renderer, consistency checker, DOCX builder; compiled `output/Deliverable-I_Ghoomo_Hamary_Sang.docx` (Proposal + Ch1) | `tools/docx-build` | ✅ |

## Verification
- `python tools/check_consistency.py` → 100 IDs defined, 48 FRs, **0 errors, 0 warnings**. The first run caught FR-01-03 (password reset) missing from the Ch1 traceability; this is fixed.
- `python tools/render_diagrams.py` → 4/4 Chapter 1 diagrams rendered.
- `python tools/build_docx.py` → DOCX with title page, TOC field, Proposal + Chapter 1, 6 figures, 20 tables; heading order matches the official structure.

## Repository status (updated 2026-12-19)
- Chapter 1 also committed in 7 parts on `docs/chapter1-iqra-kiran-parts` (content identical to `docs/chapter1-iqra-kiran`).
- Updated proposal docx and Deliverable-I image committed on `docs/source-files`.
- Diagrams re-rendered; output identical to the committed PNGs.
- All branches pushed to `origin` (GitHub). Nothing merged into `main` yet; see the branch map and merge order in `MASTER_PROGRESS.md`.

## Team actions required
1. **OQ-03:** run the questionnaire (≥ 30 responses) and 3–5 interviews, then fill in Appendix 1-C.
2. **OQ-02:** confirm the destinations and the AI Camera landmark list.
3. **OQ-05:** verify the Layla/Mindtrip citations and complete the paper bibliographic details.
4. **OQ-06:** supervisor, university and session for the title page.
5. **OQ-01:** share the university SRS sample if available (needed before Chapter 2).

## Next round
Chapter 2: SRS (Atiqa), on branch `docs/chapter2-atiqa`, built from the registry baseline.
