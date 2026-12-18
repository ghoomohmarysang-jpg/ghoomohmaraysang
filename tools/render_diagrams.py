"""Render Mermaid diagrams (docs/diagrams/*.mmd) to PNG (docs/diagrams/rendered/).

Uses a local mermaid-cli (`mmdc`) if it is installed. Otherwise it falls back to
the public mermaid.ink rendering service, which receives only the diagram text.
Usage: python tools/render_diagrams.py [--force]
"""
import base64
import shutil
import subprocess
import sys
import urllib.request
import zlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "docs" / "diagrams"
OUT = SRC / "rendered"


def render_local(mmd: Path, png: Path) -> bool:
    mmdc = shutil.which("mmdc")
    if not mmdc:
        return False
    r = subprocess.run([mmdc, "-i", str(mmd), "-o", str(png), "-b", "white", "-s", "2"],
                       capture_output=True, text=True)
    return r.returncode == 0 and png.exists()


def render_mermaid_ink(mmd: Path, png: Path) -> bool:
    payload = json.dumps({"code": mmd.read_text(encoding="utf-8"),
                          "mermaid": {"theme": "default"}}).encode("utf-8")
    token = base64.urlsafe_b64encode(zlib.compress(payload, 9)).decode("ascii")
    url = f"https://mermaid.ink/img/pako:{token}?type=png&bgColor=FFFFFF&width=1800"
    req = urllib.request.Request(url, headers={"User-Agent": "fyp-docs-renderer/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            data = resp.read()
    except Exception as exc:  # network or HTTP error
        print(f"    mermaid.ink error: {exc}")
        return False
    if not data.startswith(b"\x89PNG"):
        return False
    png.write_bytes(data)
    return True


def main() -> int:
    force = "--force" in sys.argv
    OUT.mkdir(parents=True, exist_ok=True)
    failures = []
    for mmd in sorted(SRC.glob("*.mmd")):
        png = OUT / (mmd.stem + ".png")
        if png.exists() and not force and png.stat().st_mtime >= mmd.stat().st_mtime:
            print(f"  up-to-date  {png.name}")
            continue
        ok = render_local(mmd, png) or render_mermaid_ink(mmd, png)
        print(f"  {'rendered ' if ok else 'FAILED   '}  {png.name}")
        if not ok:
            failures.append(mmd.name)
    if failures:
        print("Failed:", ", ".join(failures))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
