# Peer Review: Chapter 2 (Atiqa), reviewed by Samreen

**Date:** 2026-12-21 · **Reviewed file:** `docs/02-chapter2-srs/chapter2.md` (version 1.0 → 1.1)
**Review duty (work distribution §3):** every FR is realizable as a use case, and the actors match.

## Result

**Accepted with two corrections (applied) and one open question (OQ-08).** All 48 FRs are realized by the 34 use cases of Chapter 3 (§3.8.1 still holds: 48/48), and the user classes of Chapter 2 match the Chapter 3 actors.

## Checks

| Check | Result |
|---|---|
| Every FR in Ch2 §2.3 maps to a use case in Ch3 §3.8.1 | ✅ 48/48; no FR added, removed or renumbered, so no new use case is needed |
| Priorities and platforms in Ch2 match Ch3 §3.8.1 and registry §5 | ✅ |
| Ch2 user classes (§2.2.3) match Ch3 actors (§3.1.1) | ✅ ACT-1..3 as user classes, ACT-4..6 as interfaces (§2.4.3); Registered User specializes Guest in both |
| Guest access rules match | ✅ FR-01-05 and BR-5 match TD-12/TD-19 and UC-05 |
| Heritage verification matches | ✅ FR-12-02, C-7 and BR-3 match UC-30 and the HeritageInfo state diagram (TD-20) |
| NFR fit criteria match the use case special requirements | ✅ 3 s / 10 s / 8 s as in UC-06, UC-18, UC-19; the itinerary limit (10 s) is now also written into UC-09 |
| Ch2 values match the Ch4 schema | ⚠ two differences, fixed below |
| Details listed in Ch2 §2.6.4 are reflected in Ch3 | ✅ after this review (UC-04, UC-09, UC-13, UC-16, UC-20 updated) |

## Findings

| # | Finding | Severity | Action |
|---|---|---|---|
| 1 | FR-01-01 gave the age range as 13–100; the Ch4 schema allows 10–120 (`app_user.age`) | Medium | **Fixed in Ch2:** age, if given, 10–120 |
| 2 | FR-03-01 limited trips to 1–14 days, and §2.6.4 said this was "already in the Ch4 payload"; the Ch4 schema allows 1–30 days and 1–20 travellers | Medium | **Fixed in Ch2:** 1–30 days, 1–20 travellers. The 10 s itinerary target in NFR-01 still applies to trips of up to 7 days |
| 3 | Review moderation differs between chapters: Ch2 FR-10-02/03 and Ch3 UC-23 show a review at once and let an admin hide it later; Ch4 stores new reviews as `pending` and the rating view counts only approved reviews | Medium | **Raised as OQ-08** for the team and supervisor. Whichever answer is chosen, FR-10-02/03, UC-23 and the Ch4 data dictionary must then be aligned |
| 4 | The email (SMTP) service appears in the Ch2 context diagram but is not a Ch3 actor | Low | No change: it is infrastructure used inside UC-03, specified as a software interface (§2.4.3), not a goal-driven actor |
| 5 | Ch3 use cases did not yet contain the details Ch2 made precise (§2.6.4) | Low | **Fixed in Ch3:** UC-04 (delete account), UC-09 (origin, travellers, duration, 10 s), UC-13 (alert threshold), UC-16 (5 km default radius), UC-20 (delete sessions) |

## Re-check of Chapter 3 §3.8
§3.8.1 (FR → UC), §3.8.2 (UC → actors/modules) and §3.8.3 (NFRs) need no change: Chapter 2 kept every ID, priority and platform. Consistency check: 0 errors, 0 warnings.
