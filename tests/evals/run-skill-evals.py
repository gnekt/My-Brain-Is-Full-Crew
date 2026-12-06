#!/usr/bin/env python3
"""Skill trigger and coverage evaluation runner for My Brain Is Full — Crew.

Runs deterministic checks by default (fast, offline, zero API cost) and
supports an optional `--live` mode that evaluates real model skill routing
through an installed CLI harness (`claude`, `codex`, or `agy`).
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_EVALS = Path(__file__).resolve().parent / "skills-evals.json"


@dataclass(frozen=True)
class SkillSpec:
    """Parsed metadata and trigger phrases of one skill."""

    name: str
    path: Path
    description: str
    triggers: tuple[str, ...]
    has_en: bool
    has_it: bool


class SkillCatalog:
    """Loads all skills/*/SKILL.md files and extracts their trigger phrases."""

    def __init__(self, repo_root: Path) -> None:
        self.repo_root = repo_root
        self.skills: dict[str, SkillSpec] = {}
        self._load()

    def _load(self) -> None:
        skills_dir = self.repo_root / "skills"
        for skill_md in sorted(skills_dir.glob("*/SKILL.md")):
            spec = self._parse_skill(skill_md)
            self.skills[spec.name] = spec

    @staticmethod
    def _parse_skill(path: Path) -> SkillSpec:
        text = path.read_text(encoding="utf-8")
        match = re.match(r"\A---\r?\n(.*?)\r?\n---\r?\n", text, re.DOTALL)
        if not match:
            return SkillSpec(path.parent.name, path, "", (), False, False)
        front = match.group(1)
        name_m = re.search(r"^name:\s*(.+)$", front, re.MULTILINE)
        name = name_m.group(1).strip().strip('"') if name_m else path.parent.name
        desc_m = re.search(r"^description:\s*>?\s*\n((?:[ \t]+.*\n?)+)", front, re.MULTILINE)
        if desc_m:
            description = " ".join(line.strip() for line in desc_m.group(1).splitlines())
        else:
            inline_m = re.search(r"^description:\s*(.+)$", front, re.MULTILINE)
            description = inline_m.group(1).strip().strip('"') if inline_m else ""
        # Extract quoted trigger phrases from the description block.
        triggers = tuple(
            phrase.strip().lower()
            for phrase in re.findall(r'"([^"]+)"', description)
            if phrase.strip()
        )
        has_en = bool(re.search(r"\bEN:", description))
        has_it = bool(re.search(r"\bIT:", description))
        return SkillSpec(name, path, description, triggers, has_en, has_it)

    def check_structure(self) -> list[str]:
        """Verify frontmatter completeness and DISPATCHER.md alignment."""
        errors: list[str] = []
        dispatcher = (self.repo_root / "DISPATCHER.md").read_text(encoding="utf-8")
        for folder_name, spec in sorted(self.skills.items()):
            if spec.name != spec.path.parent.name:
                errors.append(f"{spec.path}: frontmatter name '{spec.name}' != folder '{spec.path.parent.name}'")
            if not spec.description:
                errors.append(f"{spec.name}: missing description in frontmatter")
            if not spec.has_en:
                errors.append(f"{spec.name}: missing EN: trigger phrases")
            if not spec.has_it:
                errors.append(f"{spec.name}: missing IT: trigger phrases")
            if not spec.triggers:
                errors.append(f"{spec.name}: no quoted trigger phrases found")
            if f"/{spec.name}" not in dispatcher and spec.name not in dispatcher:
                errors.append(f"{spec.name}: not referenced in DISPATCHER.md")
        return errors

    def check_collisions(self) -> list[str]:
        """Report exact trigger phrases claimed by more than one skill."""
        owners: dict[str, list[str]] = {}
        for spec in self.skills.values():
            for phrase in set(spec.triggers):
                owners.setdefault(phrase, []).append(spec.name)
        return [
            f"trigger collision on {phrase!r}: {', '.join(sorted(names))}"
            for phrase, names in sorted(owners.items())
            if len(names) > 1
        ]

    def match_prompt(self, prompt: str) -> str | None:
        """Return the skill whose longest trigger phrase appears in `prompt`, or None."""
        lower = prompt.lower()
        best_skill: str | None = None
        best_len = 0
        for spec in self.skills.values():
            for phrase in spec.triggers:
                if phrase in lower and len(phrase) > best_len:
                    best_skill = spec.name
                    best_len = len(phrase)
        return best_skill


class SkillEvaluator:
    """Evaluates skill routing cases deterministically or against a live CLI."""

    def __init__(self, catalog: SkillCatalog, cases: list[dict]) -> None:
        self.catalog = catalog
        self.cases = cases

    def check_coverage(self) -> list[str]:
        """Ensure every skill in the repo has at least one positive eval case."""
        covered = {c["skill"] for c in self.cases if c.get("skill")}
        return [
            f"{name}: has no positive eval case in skills-evals.json"
            for name in sorted(self.catalog.skills)
            if name not in covered
        ]

    def run_deterministic(self, verbose: bool = False) -> tuple[int, int, list[str]]:
        passed = 0
        failures: list[str] = []
        for case in self.cases:
            expected = case.get("skill")
            got = self.catalog.match_prompt(case["prompt"])
            if got == expected:
                passed += 1
                if verbose:
                    print(f"  ok   {expected or 'none':16} <- {case['prompt']}")
            else:
                msg = f"FAIL prompt={case['prompt']!r}: expected {expected or 'none'}, got {got or 'none'}"
                failures.append(msg)
                print(f"  {msg}")
        return passed, len(self.cases), failures

    def run_live(self, harness: str, verbose: bool = False) -> tuple[int, int, list[str]]:
        """Ask a live CLI model to pick the matching skill name (or 'none')."""
        catalog_lines = "\n".join(
            f"- {s.name}: {s.description}" for s in self.catalog.skills.values()
        )
        passed = 0
        failures: list[str] = []
        for case in self.cases:
            expected = case.get("skill") or "none"
            instruction = (
                "Given the following skill catalog, reply with ONLY the exact skill name "
                "that should handle the user message, or 'none' if no skill applies.\n\n"
                f"{catalog_lines}\n\nUser message: {case['prompt']}\nAnswer:"
            )
            cmd = self._live_cmd(harness, instruction)
            proc = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
            got = proc.stdout.strip().splitlines()[-1].strip().strip("`'\". ").lower() if proc.stdout.strip() else ""
            if got == expected:
                passed += 1
                if verbose:
                    print(f"  ok   [live:{harness}] {expected:16} <- {case['prompt']}")
            else:
                msg = f"FAIL [live:{harness}] prompt={case['prompt']!r}: expected {expected}, got {got!r}"
                failures.append(msg)
                print(f"  {msg}")
        return passed, len(self.cases), failures

    @staticmethod
    def _live_cmd(harness: str, prompt: str) -> list[str]:
        if harness == "claude":
            return ["claude", "-p", prompt]
        if harness == "codex":
            return ["codex", "exec", prompt]
        if harness == "agy":
            return ["agy", "-p", prompt]
        raise ValueError(f"Unsupported live harness: {harness}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Run skill trigger and coverage evals.")
    parser.add_argument("--evals", type=Path, default=DEFAULT_EVALS, help="Path to skills-evals.json")
    parser.add_argument("--mode", choices=["all", "structure", "collisions", "triggers"], default="all")
    parser.add_argument("--live", action="store_true", help="Run trigger evals against a live LLM CLI")
    parser.add_argument("--harness", choices=["claude", "codex", "agy"], default="claude")
    parser.add_argument("-v", "--verbose", action="store_true")
    args = parser.parse_args(argv)

    catalog = SkillCatalog(ROOT)
    data = json.loads(args.evals.read_text(encoding="utf-8"))
    evaluator = SkillEvaluator(catalog, data.get("cases", []))

    errors: list[str] = []
    if args.mode in ("all", "structure"):
        errors += catalog.check_structure()
        errors += evaluator.check_coverage()
    if args.mode in ("all", "collisions"):
        errors += catalog.check_collisions()
    if args.mode in ("all", "triggers"):
        if args.live:
            passed, total, failures = evaluator.run_live(args.harness, args.verbose)
        else:
            passed, total, failures = evaluator.run_deterministic(args.verbose)
        print(f"skill-evals: {passed}/{total} cases passed")
        errors += failures

    for err in errors:
        print(f"ERROR: {err}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
