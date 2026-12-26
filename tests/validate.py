"""Validate the tracked Markdown in the checkout, including hidden directories."""

import re
import subprocess
from pathlib import Path

import yaml


closing = re.compile(
    r"\b(?:close[sd]?|fix(?:es|ed)?|resolve[sd]?)\s*:?\s*"
    r"(?:#|[\w.-]+/[\w.-]+#|https://github\.com/[\w.-]+/[\w.-]+/issues/)\d+",
    re.I,
)
tracked = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
skills = 0
for name in tracked:
    path = Path(name)
    if path.suffix.lower() != ".md":
        continue
    if path.is_symlink():
        raise SystemExit(f"{name}: expected a regular file")
    text = path.read_text(encoding="utf-8")
    if match := closing.search(text):
        line = text.count("\n", 0, match.start()) + 1
        raise SystemExit(f"{name}:{line}: use a non-closing issue reference")
    installable = len(path.parts) == 2
    template = len(path.parts) == 3 and path.parts[0] == "templates"
    if path.name != "SKILL.md" or not (installable or template):
        continue
    skills += 1
    match = re.match(r"\A---\n(.*?)\n---(?:\n|$)", text, re.S)
    if not match:
        raise SystemExit(f"{name}: missing YAML frontmatter")
    header = match[1]
    node = yaml.compose(header, Loader=yaml.SafeLoader)
    if isinstance(node, yaml.MappingNode):
        keys = [key.value for key, _ in node.value]
        if len(set(keys)) != len(keys):
            raise SystemExit(f"{name}: duplicate frontmatter key")
    data = yaml.safe_load(header)
    if not isinstance(data, dict) or data.get("name") != path.parent.name:
        raise SystemExit(f"{name}: name must match its directory")
    description = data.get("description")
    if not isinstance(description, str) or not description.strip():
        raise SystemExit(f"{name}: missing description")

if not skills:
    raise SystemExit("No skills found")
print(f"Checked Markdown and {skills} skill headers")
