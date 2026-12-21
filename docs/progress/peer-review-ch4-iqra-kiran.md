# Peer Review: Chapter 4 (Mariyam), reviewed by Iqra Kiran

**Date:** 2026-12-21 · **Reviewed files:** `docs/04-chapter4-design/chapter4.md`, `schema.sql`, Chapter 4 diagrams
**Review duty (work distribution §3):** the design still satisfies the gathered user needs and the proposal scope. Checked against the final Chapter 2 (v1.1) and Chapter 3.

## Result

**Accepted with five corrections (applied).** Every user need N1–N11 and every in-scope item of the proposal has a design element, and the out-of-scope items stay out. The corrections close gaps between the design and the final SRS and use cases; none changes the architecture.

## Needs → design

| Need (Ch1) | Design elements (Ch4) | OK |
|---|---|---|
| N1 One place for travel information | `places`, `services` components; endpoints 8–15; Explore screens | ✅ |
| N2 Cost estimate, budget, expenses, packages | `BudgetService`, budget/expense/transport_fare tables, endpoints 23–27, §4.8.3 estimate and packages, W-2/M-4 | ✅ |
| N3 Generated, editable itinerary | `ItineraryPlanner` (TD-18), endpoints 16–21, W-2/M-3 | ✅ |
| N4 Landmark recognition with verified history | ViT classifier with confidence + margin rule (TD-15), `is_verified` gate, four-eyes verification (TD-20), W-3/M-2 | ✅ |
| N5 Chatbot | RAG pipeline with ground check (§4.8.2), endpoints 29–30 | ✅ |
| N6 English and Urdu | `_en`/`_ur` columns (TD-14), `Accept-Language`, RTL on both clients, multilingual embeddings | ✅ |
| N7 Safety, emergency, weather | `safety_info`, endpoints 35–36, one-tap call and offline cache on mobile | ✅ |
| N8 Same account and data on web and mobile | One API and database, JWT per platform (TD-05), shared TS client (TD-03) | ✅ |
| N9 Reviews, ratings, guide videos | review/guide_video tables, endpoints 32–33 | ✅ (see OQ-08) |
| N10 Saved favorites, trips, bookings | favorite/trip/booking_record tables, endpoints 13, 17, 34 | ✅ |
| N11 Admin maintains and verifies content | Admin console (TD-04), RBAC (§4.9.2), endpoints 37–42, W-4 | ✅ |

## Proposal scope

| Proposal (P.6) | Result |
|---|---|
| In scope: profiles, places and filters, AI camera on selected landmarks, budget and expenses, interest/budget planning, maps and nearby services, chatbot with recommendations, guide videos and favorites | ✅ all designed |
| Out of scope: real-time availability, real payments, recognition of every landmark, professional travel agent, costly commercial APIs | ✅ respected: booking records carry no payment; closed-set classifier; open-source models and free services only (NFR-11) |

## Findings

| # | Finding | Severity | Action |
|---|---|---|---|
| 1 | `heritage_info` had only `is_verified`. It could not represent the Ch3 §3.7.3 states (Draft, Pending Verification, Verified, Archived), a rejection reason, or UC-30 ext. 4a (the old verified version stays visible while an edit waits) | High | **Fixed:** `status` enum, `pending_content` and `rejection_reason` columns, CHECK that archived rows are never verified; reject endpoint added (no. 39); ERD and class diagram updated |
| 2 | Account deletion (Ch2 FR-01-04, designed in §4.9.3) had no endpoint | Medium | **Fixed:** `DELETE /users/me` (endpoint 7); the schema already cascades |
| 3 | Deleting a chat session (Ch2 FR-08-04) had no endpoint | Low | **Fixed:** `DELETE /chat/sessions/{id}` (endpoint 30) |
| 4 | Ch2 FR-10-04 and the Ch3 BookingRecord state diagram have *Completed*, but `booking_status` has no such value | Low | **Fixed (documented):** *Completed* is derived from the date, not stored; noted in the data dictionary and schema |
| 5 | Ch2 FR-09-01 shows each recommendation with a reason; the algorithm returned only a score | Low | **Fixed:** §4.8.3 returns the strongest term as the reason |
| 6 | Review moderation: Ch4 holds new reviews as `pending`, while Ch2/Ch3 publish them at once | Medium | Already open as **OQ-08**; no change until the team decides |
| 7 | Wireframe M-4 shows the estimate figure (Rs 36,400) as spending | Cosmetic | No change; final visuals come in development |

## Still open
- OQ-08 review moderation; OQ-02 landmark list (dataset size in §4.8.1); OQ-04 approval of Open-Meteo/OSRM (TD-13).
