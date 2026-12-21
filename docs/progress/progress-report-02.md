# Progress Report 02: 2026-12-21

**Round scope:** Chapter 3: Analysis (Samreen)

## Completed
| Part | Branch | Result |
|---|---|---|
| Chapter 3 diagrams: 6 use case, 6 activity, 7 system sequence, 1 domain model, 3 state diagrams (Mermaid sources + rendered PNGs) | `docs/chapter3-samreen` | ✅ |
| Chapter 3 sections 3.0–3.3: actors, UC-01..UC-34, use case diagrams, 10 fully dressed + 22 brief descriptions | `docs/chapter3-samreen` | ✅ |
| Chapter 3 sections 3.4–3.5: activity diagrams with web vs mobile notes, SSDs, system operations list | `docs/chapter3-samreen` | ✅ |
| Chapter 3 sections 3.6–3.7: domain model (21 classes), state diagrams for Trip, BookingRecord, HeritageInfo | `docs/chapter3-samreen` | ✅ |
| Chapter 3 section 3.8: FR → UC traceability (48/48), UC → actor/module matrix, NFR reflection, summary | `docs/chapter3-samreen` | ✅ |
| Registry §7 (UC IDs), TD-13 (guest use of AI Camera/chatbot), OQ-07 (second-admin verification) | `docs/chapter3-samreen` | ✅ |
| Tracker, checklist and this report | `docs/update-progress-ch3` | ✅ |

## Verification
- Consistency check (all six rules, including rule 6 "every FR maps to a UC in Chapter 3") → 136 IDs defined, 48 FRs, **0 errors, 0 warnings**.
- All 23 Chapter 3 diagrams rendered through mermaid.ink and checked visually.
- **Not done this round:** `tools/build_docx.py` was not run, because Python and python-docx are not installed on this machine. The tool and the checker were run as equivalent Node.js ports of the same logic. Run `python tools/build_docx.py` on a machine with Python to regenerate `output/Deliverable-I_Ghoomo_Hamary_Sang.docx` with Chapter 3 included.

## Decisions and questions raised
- **TD-13 (Proposed):** guests may use the AI Camera and the chatbot, but nothing is saved for them.
- **OQ-07 (Open):** must a second admin verify a heritage record written by another admin?

## Team actions required
1. **Mariyam:** peer-review Chapter 3 (domain classes and flows must be designable; nothing missing for the ERD/API).
2. **Atiqa:** when Chapter 2 is written, tell Samreen about any FR change, so §3.8 and registry §7 can be updated.
3. **Team / supervisor:** confirm TD-13 and answer OQ-07.
4. Earlier items still open: OQ-01 to OQ-06.

## Next round
Chapter 2 (Atiqa) and Chapter 4 (Mariyam), which takes the use cases, system operations (§3.5.8), domain model and state diagrams as input.
