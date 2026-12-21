# Progress Report 03: 2026-12-21

**Round scope:** Chapter 2: Software Requirement Specification (Atiqa), and Atiqa's peer review of Chapter 1

## Completed
| Part | Branch | Result |
|---|---|---|
| Chapter 2 context diagram (`ch2-context.mmd` + rendered PNG) | `docs/chapter2-atiqa` | ✅ |
| Sections 2.1–2.2: introduction, product perspective, functions, user classes, operating environment, constraints C-1..C-12, assumptions D-1..D-8 | `docs/chapter2-atiqa` | ✅ |
| Section 2.3: 48 FRs as "shall" statements in 12 module tables (input, output, priority, platform), web vs mobile notes | `docs/chapter2-atiqa` | ✅ |
| Sections 2.4–2.5: external interfaces; NFR-01..11 with fit criteria and verification; safety; business rules | `docs/chapter2-atiqa` | ✅ |
| Section 2.6: OBJ → FR traceability, enabling FRs, NFR → OBJ, changes vs baseline; 2.7 summary; registry §5–§6 final | `docs/chapter2-atiqa` | ✅ |
| Peer review of Chapter 1 (3 small corrections applied) | `docs/chapter2-atiqa` | ✅ |
| Trackers, checklists and this report | `docs/chapter2-atiqa` | ✅ |

## Verification
- Consistency check (all six rules) → 143 IDs defined, 48 FRs, **0 errors, 0 warnings**.
- Priority and platform of all 48 FRs in Chapter 2 compared with registry §5 by script: identical (30 M / 17 S / 1 C).
- The OBJ → FR matrix in §2.6.1 was generated from the registry's OBJ column, so it cannot differ from it.
- Context diagram rendered through mermaid.ink and checked visually.
- **Not done this round:** `tools/build_docx.py` was not run, because Python is not installed on this machine; the checker and renderer were run as Node.js ports of the same logic. Run `python tools/build_docx.py` to regenerate the DOCX with Chapters 2–4.

## Decisions and questions
- No new TD or OQ. No FR/NFR was added, removed or renumbered.
- OQ-01 stays open: the university's SRS sample is not in the repository, so IEEE 830 is used (TD-10).

## Team actions required
1. **Samreen:** peer-review Chapter 2 and re-check Chapter 3 §3.8 against Ch2 §2.6.4 (small wording updates to UC-04, UC-09, UC-13, UC-16, UC-20; no new use cases).
2. **Iqra Kiran:** see the Chapter 1 review record (`docs/progress/peer-review-ch1-atiqa.md`); peer-review Chapter 4.
3. **Team / supervisor:** provide the SRS sample (OQ-01); open items OQ-02 to OQ-06.
