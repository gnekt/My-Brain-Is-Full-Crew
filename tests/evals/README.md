# Skill Evals

This folder verifies that every skill in `skills/*/SKILL.md` declares valid multilingual trigger phrases, aligns with `DISPATCHER.md`, has no trigger collisions with other skills, and matches expected positive and negative prompts.

## Files and classes

- `skills-evals.json`: Positive (EN + IT) and negative prompt eval cases covering all 14 skills.
- `run-skill-evals.py`:
  - `SkillSpec`: Holds parsed frontmatter metadata and trigger phrases for one skill.
  - `SkillCatalog`: Loads `skills/*/SKILL.md`, checks frontmatter/dispatcher alignment, detects trigger collisions, and matches prompts deterministically.
  - `SkillEvaluator`: Runs deterministic evals (default) or live CLI model evals (`--live`).
- `skill-evals.test.sh`: Bash test wrapper auto-discovered by `bash tests/run.sh`.

## Usage

```bash
# Deterministic checks (runs automatically inside `bash tests/run.sh`)
python3 tests/evals/run-skill-evals.py -v

# Optional live LLM evaluation (manual, uses your local CLI credentials)
python3 tests/evals/run-skill-evals.py --mode triggers --live --harness claude -v
```
