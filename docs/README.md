# Deliverable-I Documentation: Ghoomo Hamary Sang

| Part | File | Owner |
|---|---|---|
| Project Proposal | [00-proposal/proposal.md](00-proposal/proposal.md) | Team |
| Chapter 1: Gathering & Analyzing Information | [01-chapter1-gathering-analyzing/chapter1.md](01-chapter1-gathering-analyzing/chapter1.md) | Iqra Kiran |
| Chapter 2: Software Requirement Specification | [02-chapter2-srs/chapter2.md](02-chapter2-srs/chapter2.md) | Atiqa |
| Chapter 3: Analysis | [03-chapter3-analysis/chapter3.md](03-chapter3-analysis/chapter3.md) | Samreen |
| Chapter 4: Design | [04-chapter4-design/chapter4.md](04-chapter4-design/chapter4.md) | Mariyam |

**Shared references:** [requirements registry](shared/requirements-registry.md) · [platform matrix](shared/platform-matrix.md) · [technical decisions](shared/technical-decisions.md) · [glossary](shared/glossary.md) · [open questions](shared/open-questions.md)
**Team:** [work distribution](team/work-distribution.md) · progress: [/MASTER_PROGRESS.md](../MASTER_PROGRESS.md)

**Diagrams:** Mermaid sources live in `diagrams/*.mmd`, with rendered PNGs in `diagrams/rendered/`. Inside a chapter, a diagram is referenced as `![Figure x: caption](../diagrams/rendered/name.png)`, and its source sits next to it in `diagrams/name.mmd`.

**Git workflow:** one branch per part (`docs/chapterN-<student>`), one commit per section group, pushed to GitHub, merged into `main` by pull request. The branch map is in `MASTER_PROGRESS.md`.

**Build the DOCX** (the tools are in `tools/`):
```
pip install python-docx
python tools/render_diagrams.py
python tools/check_consistency.py
python tools/build_docx.py
```
