"""Checks the skills' format, links and scripts. Needs only Python 3."""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
errors = []

skills = sorted(p.parent for p in (ROOT / "skills").glob("*/SKILL.md"))
agents = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
readme = (ROOT / "README.md").read_text(encoding="utf-8")

for folder in skills:
    text = (folder / "SKILL.md").read_text(encoding="utf-8")
    match = re.match(r"---\n(.*?)\n---\n(.+)", text, re.S)
    if not match:
        errors.append(f"{folder.name}: no frontmatter")
        continue
    fields = dict(line.split(": ", 1) for line in match[1].splitlines())
    name, description = fields.get("name", ""), fields.get("description", "")
    if name != folder.name:
        errors.append(f"{folder.name}: name does not match the folder")
    if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", name) or len(name) > 64:
        errors.append(f"{folder.name}: bad name")
    if not 1 <= len(description) <= 1024 or ": " in description:
        errors.append(f"{folder.name}: bad description")
    if len(text.splitlines()) > 500:
        errors.append(f"{folder.name}: longer than 500 lines")
    if name != "arcade-safety" and "Load `arcade-safety` first." not in text:
        errors.append(f"{folder.name}: does not load arcade-safety first")
    for place, label in ((agents, "AGENTS.md"), (readme, "README.md")):
        if f"skills/{name}/SKILL.md" not in place:
            errors.append(f"{folder.name}: not listed in {label}")

names = {s.name for s in skills}
scripts = {p.name for p in (ROOT / "skills/arcade-safety/scripts").iterdir()}
for page in ROOT.rglob("*.md"):
    text = page.read_text(encoding="utf-8")
    where = page.relative_to(ROOT)
    for link in re.findall(r"\]\(([^)#]+)", text):
        if not re.match(r"https?://|\.\./\.\./archive/", link) and not (page.parent / link).exists():
            errors.append(f"{where}: broken link {link}")
    for image in re.findall(r'<(?:img|source)[^>]*\b(?:src|srcset)="([^"]+)"', text):
        if not (page.parent / image).exists():
            errors.append(f"{where}: missing image {image}")
    for used in re.findall(r"`(arcade-[a-z-]+)`", text):
        if used not in names:
            errors.append(f"{where}: unknown skill {used}")
    for used in re.findall(r"\b([A-Z][a-z]+-[A-Za-z]+\.ps1)\b", text):
        if used not in scripts | {"Run-Tests.ps1"}:
            errors.append(f"{where}: unknown script {used}")

for script in [*ROOT.rglob("*.ps1"), *ROOT.rglob("*.psm1")]:
    if not script.read_bytes().isascii():
        errors.append(f"{script.name}: must be plain ASCII for PowerShell 5.1")

print("\n".join(errors) or f"{len(skills)} skills are fine.")
sys.exit(bool(errors))
