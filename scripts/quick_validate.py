#!/usr/bin/env python3

from __future__ import annotations

import re
import sys
from pathlib import Path


KEBAB_CASE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")


def fail(message: str) -> None:
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(1)


def parse_scalar(value: str):
    lowered = value.lower()
    if lowered in {"true", "false"}:
        return lowered == "true"
    if lowered in {"null", "~"}:
        return None
    if (value.startswith('"') and value.endswith('"')) or (value.startswith("'") and value.endswith("'")):
        return value[1:-1]
    return value


def parse_frontmatter(text: str) -> dict:
    lines = text.splitlines()
    if len(lines) < 3 or lines[0].strip() != "---":
        fail("SKILL.md must start with YAML frontmatter")

    try:
        end_index = next(index for index in range(1, len(lines)) if lines[index].strip() == "---")
    except StopIteration:
        fail("YAML frontmatter must end with '---'")

    frontmatter_lines = lines[1:end_index]
    if not frontmatter_lines:
        fail("YAML frontmatter cannot be empty")

    root: dict = {}
    stack: list[tuple[int, dict]] = [(-1, root)]

    for raw_line in frontmatter_lines:
        if not raw_line.strip() or raw_line.lstrip().startswith("#"):
            continue

        indent = len(raw_line) - len(raw_line.lstrip(" "))
        stripped = raw_line.strip()
        if stripped.startswith("-"):
            fail("YAML frontmatter must be a mapping")
        if ":" not in stripped:
            fail(f"Invalid YAML frontmatter line: {raw_line}")

        key, value = stripped.split(":", 1)
        key = key.strip()
        value = value.strip()
        if not key:
            fail("YAML frontmatter contains an empty key")

        while stack and indent <= stack[-1][0]:
            stack.pop()
        if not stack:
            fail("Invalid YAML frontmatter indentation")

        current = stack[-1][1]
        if value == "":
            nested: dict = {}
            current[key] = nested
            stack.append((indent, nested))
        else:
            current[key] = parse_scalar(value)

    if not isinstance(root, dict):
        fail("YAML frontmatter must be a mapping")
    return root


def validate_skill_dir(skill_dir: Path) -> None:
    skill_md = skill_dir / "SKILL.md"
    if not skill_md.is_file():
        fail(f"Missing SKILL.md: {skill_md}")

    data = parse_frontmatter(skill_md.read_text(encoding="utf-8"))

    for key in ("name", "description"):
        if key not in data:
            fail(f"Missing required frontmatter key '{key}' in {skill_md}")

    name = data["name"]
    if not isinstance(name, str) or not KEBAB_CASE.fullmatch(name):
        fail(f"Frontmatter 'name' must be kebab-case in {skill_md}")

    if skill_dir.name != name:
        fail(f"Directory name '{skill_dir.name}' must match frontmatter name '{name}'")

    description = data["description"]
    if not isinstance(description, str) or not description.strip():
        fail(f"Frontmatter 'description' must be a non-empty string in {skill_md}")
    if "\n" in description or "\r" in description:
        fail(f"Frontmatter 'description' must be single-line in {skill_md}")

    print(f"OK: {skill_dir}")


def main(argv: list[str]) -> None:
    if len(argv) != 2:
        fail("Usage: quick_validate.py <skill-dir>")
    validate_skill_dir(Path(argv[1]).resolve())


if __name__ == "__main__":
    main(sys.argv)
