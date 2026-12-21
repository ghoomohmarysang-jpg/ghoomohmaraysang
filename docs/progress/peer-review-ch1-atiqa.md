# Peer Review: Chapter 1 (Iqra Kiran), reviewed by Atiqa

**Date:** 2026-12-21 · **Reviewed file:** `docs/01-chapter1-gathering-analyzing/chapter1.md`
**Review duty (work distribution §3):** every finding of Chapter 1 maps to an FR/NFR that Chapter 2 formalizes.

## Result

**Accepted with three small corrections (applied).** All eleven user needs (N1–N11) and all six gaps (G1–G6) map to modules and to requirements that are now final in Chapter 2. Every one of the 48 FRs is traced from a need in Table 1.6 (consistency rule 3: 0 errors).

## Checks

| Check | Result |
|---|---|
| Every need N1–N11 maps to at least one FR and NFR (Table 1.6) | ✅ |
| Every gap G1–G6 maps to a module or a decision (§1.6.3) | ✅ G1–G5 to modules, G6 to TD-01 |
| Every FR in the registry is traced from a need | ✅ 48/48 |
| Actors in Table 1.1 match ACT-1..ACT-6 and the Chapter 2 user classes (§2.2.3) | ✅ |
| Constraints from the feasibility study appear in Chapter 2 | ✅ §2.2.5 C-1 (cost), C-8 (landmark list), C-10 (OSM attribution), C-12 (schedule) |
| Privacy and accuracy points of §1.10.5 appear as NFRs | ✅ NFR-05, NFR-10 |
| No invented survey or interview data | ✅ Appendix 1-C is still a template (OQ-03) |

## Findings

| # | Finding | Severity | Action |
|---|---|---|---|
| 1 | §1.7.1 gives *need* priorities (N5 chatbot = Should; N9, N10 = Should), while the registry gives some of their FRs *Must* (FR-08-01, FR-08-02, FR-02-04, FR-03-04, FR-10-03). Without an explanation this reads as a contradiction | Medium | **Fixed:** note added under §1.7.1 explaining need vs requirement priority; Chapter 2 §2.3.1 states the rule |
| 2 | Table 1.6, row N5: the chatbot answers in English and Urdu (FR-08-01 serves OBJ-4), but OBJ-4 and NFR-04 were missing | Low | **Fixed:** OBJ-4 and NFR-04 added to row N5 |
| 3 | §1.7.1 lists "advanced route optimization" as *Could*, but no FR covers it, so it looked like a missing requirement | Low | **Fixed:** marked as beyond FR-06-03 and not in the baseline |
| 4 | The password-reset email (FR-01-03) depends on an SMTP service that the economic feasibility (§1.10.3) does not list | Low | No change to Chapter 1. Recorded in Chapter 2 as dependency D-5 and as a software interface (§2.4.3); a free tier is enough |
| 5 | Need N10 (lost plans and favorites) is "validated by" Q8, which asks about planning *time*, not about losing plans | Low | No change now, because the questionnaire may already be in use. Suggestion for the team: when the results are entered in Appendix 1-C, use the open questions and the interviews as evidence for N10 |

## Still open (not part of this review)
- OQ-03: survey and interview results (team).
- OQ-05: Layla/Mindtrip citations and full bibliographic details of references 1–5 (Iqra Kiran).
