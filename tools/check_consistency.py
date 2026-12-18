"""Cross-chapter consistency checks for the Deliverable-I documentation.

Checks:
  1. Every ID used in docs (FR, NFR, MOD, OBJ, ACT, TD, OQ, UC) is defined in the registry/logs.
  2. Ranges like FR-02-01..04 expand to defined IDs.
  3. Every registry FR is traced in Chapter 1 (needs -> requirements table).
  4. Every image referenced from a chapter exists, or has a Mermaid source to render it from.
  5. Every Mermaid source is referenced by some document.
  6. (When chapters exist) every FR maps to >=1 UC in Chapter 3, and every Chapter 3 entity is in schema.sql.
Exit code 0 means all checks passed.
Usage: python tools/check_consistency.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
REG = DOCS / "shared" / "requirements-registry.md"
TDS = DOCS / "shared" / "technical-decisions.md"
OQS = DOCS / "shared" / "open-questions.md"

ID_RE = re.compile(r"\b(FR-\d{2}-\d{2}(?:\.\.\d{2})?|NFR-\d{2}|MOD-\d{2}|OBJ-\d|ACT-\d|TD-\d{2}|OQ-\d{2}|UC-\d{2})\b")
errors, warnings = [], []


def defined_ids() -> set:
    ids = set()
    for f in (REG, TDS, OQS):
        for line in f.read_text(encoding="utf-8").splitlines():
            m = re.match(r"\|\s*([A-Z]+-[\d-]+)\s*\|", line)
            if m:
                ids.add(m.group(1))
    return ids


def expand(token: str) -> list:
    m = re.match(r"(FR-\d{2}-)(\d{2})\.\.(\d{2})", token)
    if not m:
        return [token]
    return [f"{m.group(1)}{i:02d}" for i in range(int(m.group(2)), int(m.group(3)) + 1)]


def used_ids(text: str) -> set:
    out = set()
    for tok in ID_RE.findall(text):
        out.update(expand(tok))
    return out


def main() -> int:
    defined = defined_ids()
    md_files = sorted(p for p in DOCS.rglob("*.md")) + [ROOT / "MASTER_PROGRESS.md"]

    # 1 + 2: all used IDs defined
    for f in md_files:
        for i in sorted(used_ids(f.read_text(encoding="utf-8")) - defined):
            if i.startswith("UC-") and not (DOCS / "03-chapter3-analysis" / "chapter3.md").exists():
                continue
            errors.append(f"{f.relative_to(ROOT)}: undefined ID {i}")

    # 3: every FR traced in Chapter 1
    reg_frs = {i for i in defined if i.startswith("FR-")}
    ch1 = DOCS / "01-chapter1-gathering-analyzing" / "chapter1.md"
    if ch1.exists():
        traced = {i for i in used_ids(ch1.read_text(encoding="utf-8")) if i.startswith("FR-")}
        for fr in sorted(reg_frs - traced):
            errors.append(f"chapter1.md: {fr} not traced to any need")

    # 4 + 5: images and diagram sources
    referenced_stems = set()
    for f in md_files:
        text = re.sub(r"```.*?```|`[^`]*`", "", f.read_text(encoding="utf-8"), flags=re.S)
        for img in re.findall(r"!\[[^\]]*\]\(([^)]+)\)", text):
            p = (f.parent / img).resolve()
            referenced_stems.add(p.stem)
            if not p.exists():
                src = DOCS / "diagrams" / (p.stem + ".mmd")
                (warnings if src.exists() else errors).append(
                    f"{f.relative_to(ROOT)}: image {img} missing" + (" (run render_diagrams.py)" if src.exists() else ""))
    for mmd in (DOCS / "diagrams").glob("*.mmd"):
        if mmd.stem not in referenced_stems:
            warnings.append(f"diagram {mmd.name} is not referenced by any document")

    # 6: later chapters
    ch3 = DOCS / "03-chapter3-analysis" / "chapter3.md"
    if ch3.exists():
        t3 = ch3.read_text(encoding="utf-8")
        for fr in sorted(reg_frs - used_ids(t3)):
            errors.append(f"chapter3.md: {fr} not mapped to any use case")
    schema = DOCS / "04-chapter4-design" / "schema.sql"
    if schema.exists():
        sql = schema.read_text(encoding="utf-8").lower()
        reg_text = REG.read_text(encoding="utf-8")
        ents = re.findall(r"`([A-Z][A-Za-z]+)`", reg_text.split("## 8.")[1].split("##")[0])
        for e in ents:
            snake = re.sub(r"(?<!^)(?=[A-Z])", "_", e).lower()
            if snake not in sql:
                errors.append(f"schema.sql: entity {e} ({snake}) has no table")

    for w in warnings:
        print("WARN ", w)
    for e in errors:
        print("ERROR", e)
    print(f"\n{len(defined)} IDs defined · {len(reg_frs)} FRs · {len(errors)} errors · {len(warnings)} warnings")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
