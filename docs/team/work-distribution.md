# Deliverable-I Work Distribution

**Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
**Platforms:** Web Application (Next.js) + Mobile Application (React Native/Expo) on one shared FastAPI backend

## 1. Assignment

| Student | Chapter | Main outputs | Checklist |
|---|---|---|---|
| **Iqra Kiran** (Student 1) | Ch1: Gathering & Analyzing Information | Information-gathering instruments, literature review, existing-system comparison, findings → requirement baseline, feasibility study | [student-1-iqra-kiran.md](student-1-iqra-kiran.md) |
| **Atiqa** (Student 2) | Ch2: Software Requirement Specification (IEEE 830) | Detailed FR/NFR statements, user classes, operating environment, external interfaces, OBJ → FR traceability | [student-2-atiqa.md](student-2-atiqa.md) |
| **Samreen** (Student 3) | Ch3: Analysis (UML) | Use case diagrams and descriptions, activity diagrams, system sequence diagrams, domain model, state diagrams, FR → UC traceability | [student-3-samreen.md](student-3-samreen.md) |
| **Mariyam** (Student 4) | Ch4: Design | Architecture, component/deployment diagrams, class diagram, design sequence diagrams, ERD + data dictionary + SQL schema, API design, AI design, UI wireframes (web + mobile) | [student-4-mariyam.md](student-4-mariyam.md) |

The **Project Proposal** (`docs/00-proposal/proposal.md`) is shared and owned by the whole team.

## 2. Hand-off chain (how the chapters connect)

```mermaid
flowchart LR
    P[Proposal<br/>OBJ-1..5, scope] --> C1[Ch1 · Iqra<br/>Findings → MOD + FR/NFR baseline]
    C1 --> C2[Ch2 · Atiqa<br/>Formal FR/NFR in SRS]
    C2 --> C3[Ch3 · Samreen<br/>UC-nn mapped to FR]
    C3 --> C4[Ch4 · Mariyam<br/>Classes, ERD, API, UI per UC]
    R[(shared/requirements-registry.md)] -.IDs.-> C1 & C2 & C3 & C4
```

| From → To | What is handed over |
|---|---|
| Proposal → Ch1 | Objectives, scope, related work, technology stack |
| Ch1 → Ch2 | Requirement baseline (MOD, FR, NFR IDs) in the registry; user classes from the stakeholder analysis; constraints from the feasibility study |
| Ch2 → Ch3 | Final FR list with priority and platform; actors; NFRs that affect analysis (e.g. AI response limits) |
| Ch3 → Ch4 | Use cases, domain model classes, system sequence diagrams, state diagrams |
| Ch4 → all | Final entity names (update registry §8), architecture decisions (TD log) |

## 3. Peer-review duty (consistency)

| Reviewer | Reviews | Checks |
|---|---|---|
| Atiqa | Ch1 | Every finding maps to an FR/NFR she will formalize |
| Samreen | Ch2 | Every FR is realizable as a use case; actors match |
| Mariyam | Ch3 | Domain classes and flows can be designed; nothing is missing for the ERD/API |
| Iqra Kiran | Ch4 | The design still satisfies the gathered user needs and the proposal scope |

## 4. Shared rules
1. Use only IDs that exist in `docs/shared/requirements-registry.md`. Add new IDs there first.
2. Mention **both Web and Mobile** wherever behaviour differs (see `docs/shared/platform-matrix.md`).
3. Record any decision not in the proposal in `docs/shared/technical-decisions.md`.
4. Put unresolved items in `docs/shared/open-questions.md`. Never invent data such as survey results.
5. Diagrams are Mermaid sources in `docs/diagrams/` named `chN-<name>.mmd`, and they are referenced from the chapter.
6. Update `MASTER_PROGRESS.md` and your own checklist when you finish a task.
7. Each part of the work is committed on its own Git branch (e.g. `docs/chapter2-atiqa`), split into one commit per section group, and pushed to GitHub. Branches are merged into `main` through pull requests (see the branch map in `MASTER_PROGRESS.md`).
8. Before committing, run `python tools/check_consistency.py`; it must report 0 errors.
